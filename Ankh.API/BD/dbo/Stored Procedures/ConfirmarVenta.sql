-- RF-17: confirma la venta y descuenta el stock en el mismo momento.
-- @ItemsJson: [{"idProducto":"...","cantidad":2}, ...]
CREATE PROCEDURE [dbo].[ConfirmarVenta]
@ItemsJson NVARCHAR(MAX),
@Cliente   VARCHAR(150) = NULL,
@IdUsuario UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Raw TABLE (IdProducto UNIQUEIDENTIFIER NULL, Cantidad INT NULL);
    INSERT INTO @Raw
    SELECT TRY_CAST(JSON_VALUE([value], '$.idProducto') AS UNIQUEIDENTIFIER), TRY_CAST(JSON_VALUE([value], '$.cantidad') AS INT)
    FROM OPENJSON(@ItemsJson);

    IF NOT EXISTS (SELECT 1 FROM @Raw)
        THROW 50130, N'La venta no tiene productos', 1;
    IF EXISTS (SELECT 1 FROM @Raw WHERE IdProducto IS NULL OR Cantidad IS NULL OR Cantidad <= 0)
        THROW 50131, N'Las cantidades de la venta deben ser números enteros mayores a cero', 1;

    DECLARE @Items TABLE (IdProducto UNIQUEIDENTIFIER NOT NULL, Cantidad INT NOT NULL);
    INSERT INTO @Items SELECT IdProducto, SUM(Cantidad) FROM @Raw GROUP BY IdProducto;

    DECLARE @Msg NVARCHAR(2000), @Lista NVARCHAR(MAX);

    SET @Lista = STUFF((SELECT '; "' + ISNULL(p.Nombre, 'producto inexistente') + '"'
                        FROM @Items i LEFT JOIN [dbo].[Productos] p ON p.Id = i.IdProducto
                        WHERE p.Id IS NULL OR p.Descontinuado = 1
                        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '');
    IF @Lista IS NOT NULL
    BEGIN
        SET @Msg = LEFT(CONCAT(N'Productos no disponibles: ', @Lista), 2000);
        THROW 50132, @Msg, 1;
    END

    DECLARE @IdVenta UNIQUEIDENTIFIER = NEWID(), @Numero VARCHAR(20), @Total DECIMAL(14,2);
    DECLARE @IdProducto UNIQUEIDENTIFIER, @Cantidad INT, @Delta INT, @Motivo VARCHAR(300);

    BEGIN TRAN
        -- RF-17 escenario 2: stock insuficiente -> bloquea y muestra el stock real
        SET @Lista = STUFF((SELECT '; "' + p.Nombre + '": disponible ' + CAST(p.Stock AS VARCHAR(10)) + ', solicitado ' + CAST(i.Cantidad AS VARCHAR(10))
                            FROM @Items i
                            INNER JOIN [dbo].[Productos] p WITH (UPDLOCK, HOLDLOCK) ON p.Id = i.IdProducto
                            WHERE p.Stock < i.Cantidad
                            FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '');
        IF @Lista IS NOT NULL
        BEGIN
            SET @Msg = LEFT(CONCAT(N'Stock insuficiente. ', @Lista), 2000);
            THROW 50138, @Msg, 1;
        END

        INSERT INTO [dbo].[Ventas] (Id, IdUsuario, Cliente) VALUES (@IdVenta, @IdUsuario, @Cliente);
        SELECT @Numero = Numero FROM [dbo].[Ventas] WHERE Id = @IdVenta;

        INSERT INTO [dbo].[VentasDetalle] (IdVenta, IdProducto, Cantidad, PrecioUnitario)
        SELECT @IdVenta, i.IdProducto, i.Cantidad, p.Precio
        FROM @Items i INNER JOIN [dbo].[Productos] p ON p.Id = i.IdProducto;

        SELECT @Total = SUM(Cantidad * PrecioUnitario) FROM [dbo].[VentasDetalle] WHERE IdVenta = @IdVenta;
        UPDATE [dbo].[Ventas] SET Total = @Total WHERE Id = @IdVenta;

        SET @Motivo = CONCAT('Venta ', @Numero);
        DECLARE cur CURSOR LOCAL STATIC FORWARD_ONLY FOR SELECT IdProducto, Cantidad FROM @Items;
        OPEN cur;
        FETCH NEXT FROM cur INTO @IdProducto, @Cantidad;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @Delta = -@Cantidad;
            EXEC [dbo].[RegistrarMovimientoInventario] @IdProducto, 'Venta', @Delta, @Motivo, @IdVenta, @IdUsuario;
            FETCH NEXT FROM cur INTO @IdProducto, @Cantidad;
        END
        CLOSE cur; DEALLOCATE cur;
    COMMIT TRAN

    SELECT @IdVenta AS Id, @Numero AS Numero, @Total AS Total;
END

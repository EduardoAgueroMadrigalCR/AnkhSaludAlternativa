-- @ItemsJson: [{"idProducto":"...","cantidad":2}, ...]
CREATE PROCEDURE [dbo].[ConfirmarVenta]
@ItemsJson           NVARCHAR(MAX),
@Cliente             VARCHAR(150) = NULL,
@IdUsuario           UNIQUEIDENTIFIER = NULL,
@ClienteDocumento    VARCHAR(30) = NULL,
@ClienteNombre       VARCHAR(150) = NULL,
@ClienteCorreo       VARCHAR(150) = NULL,
@PorcentajeDescuento DECIMAL(5,2) = 0,
@EsAdministrador     BIT = 0,
@ExigirDocumento     BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @ClienteDocumento = NULLIF(LTRIM(RTRIM(@ClienteDocumento)), '');
    SET @ClienteNombre    = NULLIF(LTRIM(RTRIM(@ClienteNombre)), '');
    SET @ClienteCorreo    = NULLIF(LTRIM(RTRIM(@ClienteCorreo)), '');
    SET @PorcentajeDescuento = ISNULL(@PorcentajeDescuento, 0);
    IF @ClienteNombre IS NOT NULL SET @Cliente = @ClienteNombre;

    IF @ExigirDocumento = 1 AND @ClienteDocumento IS NULL
        THROW 50160, N'Complete los datos obligatorios del cliente (documento de identificación) antes de generar la factura', 1;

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

    DECLARE @Subtotal DECIMAL(14,2), @MontoDescuento DECIMAL(14,2), @Limite INT;
    SELECT @Subtotal = SUM(i.Cantidad * p.Precio) FROM @Items i INNER JOIN [dbo].[Productos] p ON p.Id = i.IdProducto;

    IF @PorcentajeDescuento < 0 OR @PorcentajeDescuento > 100
        THROW 50164, N'El porcentaje de descuento debe estar entre 0 y 100', 1;

    SET @Limite = ISNULL(CASE WHEN @EsAdministrador = 1 THEN [dbo].[fn_Config]('LimiteDescuentoAdministrador')
                              ELSE [dbo].[fn_Config]('LimiteDescuentoVendedor') END, 0);
    IF @PorcentajeDescuento > @Limite
    BEGIN
        SET @Msg = CASE WHEN @EsAdministrador = 1
            THEN CONCAT(N'El descuento de ', CAST(@PorcentajeDescuento AS VARCHAR(10)), N'% supera el máximo permitido (', @Limite, N'%)')
            ELSE CONCAT(N'El descuento de ', CAST(@PorcentajeDescuento AS VARCHAR(10)), N'% supera el límite autorizado para el Vendedor (', @Limite, N'%). Solicite la autorización de un Administrador')
            END;
        THROW 50163, @Msg, 1;
    END

    SET @MontoDescuento = ROUND(@Subtotal * @PorcentajeDescuento / 100.0, 2);

    DECLARE @IdVenta UNIQUEIDENTIFIER = NEWID(), @Numero VARCHAR(20), @Total DECIMAL(14,2) = @Subtotal - @MontoDescuento;
    DECLARE @IdProducto UNIQUEIDENTIFIER, @Cantidad INT, @Delta INT, @Motivo VARCHAR(300);

    BEGIN TRAN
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

        INSERT INTO [dbo].[Ventas] (Id, IdUsuario, Cliente, ClienteDocumento, ClienteNombre, ClienteCorreo)
        VALUES (@IdVenta, @IdUsuario, @Cliente, @ClienteDocumento, @ClienteNombre, @ClienteCorreo);
        SELECT @Numero = Numero FROM [dbo].[Ventas] WHERE Id = @IdVenta;

        INSERT INTO [dbo].[VentasDetalle] (IdVenta, IdProducto, Cantidad, PrecioUnitario)
        SELECT @IdVenta, i.IdProducto, i.Cantidad, p.Precio
        FROM @Items i INNER JOIN [dbo].[Productos] p ON p.Id = i.IdProducto;

        UPDATE [dbo].[Ventas]
        SET Subtotal = @Subtotal, PorcentajeDescuento = @PorcentajeDescuento, MontoDescuento = @MontoDescuento, Total = @Total
        WHERE Id = @IdVenta;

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

    SELECT @IdVenta AS Id, @Numero AS Numero, @Total AS Total, @Subtotal AS Subtotal, @MontoDescuento AS MontoDescuento;
END

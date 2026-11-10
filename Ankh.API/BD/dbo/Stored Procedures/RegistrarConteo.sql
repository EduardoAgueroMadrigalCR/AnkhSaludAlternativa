-- RF-20: compara lo contado con el sistema. Coincide -> conforme. Difiere -> ajuste de inventario + alerta al administrador.
-- @ItemsJson: [{"idProducto":"...","cantidad":10}, ...]
CREATE PROCEDURE [dbo].[RegistrarConteo]
@IdConteoProgramado UNIQUEIDENTIFIER = NULL,
@ItemsJson          NVARCHAR(MAX),
@IdUsuario          UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Raw TABLE (IdProducto UNIQUEIDENTIFIER NULL, Cantidad INT NULL);
    INSERT INTO @Raw
    SELECT TRY_CAST(JSON_VALUE([value], '$.idProducto') AS UNIQUEIDENTIFIER), TRY_CAST(JSON_VALUE([value], '$.cantidad') AS INT)
    FROM OPENJSON(@ItemsJson);

    IF NOT EXISTS (SELECT 1 FROM @Raw)
        THROW 50140, N'Ingrese la cantidad contada de al menos un producto', 1;
    IF EXISTS (SELECT 1 FROM @Raw WHERE IdProducto IS NULL OR Cantidad IS NULL OR Cantidad < 0)
        THROW 50141, N'Hay cantidades inválidas en el conteo (deben ser números enteros iguales o mayores a cero)', 1;

    DECLARE @Items TABLE (IdProducto UNIQUEIDENTIFIER NOT NULL, Cantidad INT NOT NULL);
    INSERT INTO @Items SELECT IdProducto, MAX(Cantidad) FROM @Raw GROUP BY IdProducto;

    IF EXISTS (SELECT 1 FROM @Items i LEFT JOIN [dbo].[Productos] p ON p.Id = i.IdProducto WHERE p.Id IS NULL)
        THROW 50083, N'El producto no existe', 1;

    IF @IdConteoProgramado IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM [dbo].[ConteosProgramados] WHERE Id = @IdConteoProgramado AND Estado = 'Habilitado')
        THROW 50143, N'El conteo programado no está habilitado', 1;

    DECLARE @IdConteo UNIQUEIDENTIFIER = NEWID(), @Total INT = 0, @Disc INT = 0;
    DECLARE @IdProducto UNIQUEIDENTIFIER, @Contada INT, @Stock INT, @Nombre VARCHAR(150), @Dif INT, @Motivo VARCHAR(300), @Msg VARCHAR(400);
    DECLARE @Responsable VARCHAR(100) = ISNULL((SELECT Nombre FROM [dbo].[Usuarios] WHERE Id = @IdUsuario), 'Sistema');

    BEGIN TRAN
        INSERT INTO [dbo].[ConteosFisicos] (Id, IdConteoProgramado, IdUsuario) VALUES (@IdConteo, @IdConteoProgramado, @IdUsuario);

        DECLARE cur CURSOR LOCAL STATIC FORWARD_ONLY FOR
            SELECT i.IdProducto, i.Cantidad, p.Stock, p.Nombre
            FROM @Items i INNER JOIN [dbo].[Productos] p ON p.Id = i.IdProducto;
        OPEN cur;
        FETCH NEXT FROM cur INTO @IdProducto, @Contada, @Stock, @Nombre;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @Dif = @Contada - @Stock;
            SET @Total = @Total + 1;

            INSERT INTO [dbo].[ConteosFisicosDetalle] (IdConteo, IdProducto, StockSistema, CantidadContada, Diferencia)
            VALUES (@IdConteo, @IdProducto, @Stock, @Contada, @Dif);

            -- RF-20 escenario 2: discrepancia -> ajuste + notificacion al administrador
            IF @Dif <> 0
            BEGIN
                SET @Disc = @Disc + 1;
                SET @Motivo = CONCAT('Conteo fisico: sistema ', @Stock, ', contado ', @Contada);
                EXEC [dbo].[RegistrarMovimientoInventario] @IdProducto, 'AjusteConteo', @Dif, @Motivo, @IdConteo, @IdUsuario;

                SET @Msg = CONCAT('Discrepancia en "', @Nombre, '": sistema ', @Stock, ', conteo fisico ', @Contada,
                                  ' (diferencia ', CASE WHEN @Dif > 0 THEN '+' ELSE '' END, @Dif, '). Ajuste aplicado. Responsable: ', @Responsable);
                INSERT INTO [dbo].[AlertasInventario] (Id, Tipo, Destino, IdProducto, Mensaje)
                VALUES (NEWID(), 'DiscrepanciaConteo', 'Administrador', @IdProducto, @Msg);
            END

            FETCH NEXT FROM cur INTO @IdProducto, @Contada, @Stock, @Nombre;
        END
        CLOSE cur; DEALLOCATE cur;

        UPDATE [dbo].[ConteosFisicos] SET TotalProductos = @Total, Discrepancias = @Disc WHERE Id = @IdConteo;

        IF @IdConteoProgramado IS NOT NULL
            UPDATE [dbo].[ConteosProgramados] SET Estado = 'Completado', FechaCompletado = GETDATE() WHERE Id = @IdConteoProgramado;
    COMMIT TRAN

    SELECT @IdConteo AS Id, @Total AS TotalProductos, @Total - @Disc AS Conformes, @Disc AS Discrepancias;
END

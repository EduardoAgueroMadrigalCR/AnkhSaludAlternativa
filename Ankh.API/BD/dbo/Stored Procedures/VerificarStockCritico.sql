-- Devuelve la notificacion creada (para enviarla por correo) o ninguna fila si no hay nada nuevo.
CREATE PROCEDURE [dbo].[VerificarStockCritico]
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Nuevos TABLE (IdProducto UNIQUEIDENTIFIER, Codigo VARCHAR(30), Nombre VARCHAR(150));
    DECLARE @Id UNIQUEIDENTIFIER = NEWID(), @Cantidad INT, @Lista NVARCHAR(MAX), @Asunto VARCHAR(200), @Mensaje VARCHAR(1500);

    BEGIN TRAN
        -- evita que la verificacion periodica y una venta creen la misma notificacion al mismo tiempo
        EXEC sp_getapplock @Resource = N'Ankh_StockCritico', @LockMode = 'Exclusive', @LockOwner = 'Transaction', @LockTimeout = 10000;

        INSERT INTO @Nuevos
        SELECT p.Id, p.CodigoProducto, p.Nombre
        FROM [dbo].[Productos] p
        WHERE p.Descontinuado = 0 AND p.Stock <= 0
          AND NOT EXISTS (SELECT 1 FROM [dbo].[AlertasInventario] a
                          WHERE a.IdProducto = p.Id AND a.Tipo = 'StockCero' AND a.Estado = 'Abierta');
        SET @Cantidad = @@ROWCOUNT;

        IF @Cantidad = 0
        BEGIN
            COMMIT TRAN;
            RETURN;
        END

        INSERT INTO [dbo].[AlertasInventario] (Id, Tipo, Destino, IdProducto, Mensaje)
        SELECT NEWID(), 'StockCero', 'Inventario', IdProducto, LEFT(CONCAT('Sin stock: "', Nombre, '" (', Codigo, ') llegó a 0 unidades'), 400)
        FROM @Nuevos;

        SET @Lista = STUFF((SELECT '; ' + Nombre + ' (' + Codigo + ')' FROM @Nuevos ORDER BY Nombre
                            FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '');
        SET @Asunto = CASE WHEN @Cantidad = 1
                           THEN LEFT(CONCAT('Alerta de inventario: ', (SELECT TOP 1 Nombre FROM @Nuevos), ' sin stock'), 200)
                           ELSE CONCAT('Alerta de inventario: ', @Cantidad, ' productos sin stock') END;
        SET @Mensaje = LEFT(CONCAT(CASE WHEN @Cantidad = 1 THEN 'Producto sin existencias: ' ELSE 'Productos sin existencias: ' END, @Lista), 1500);

        INSERT INTO [dbo].[NotificacionesInventario] (Id, Tipo, Asunto, Mensaje, CantidadProductos)
        VALUES (@Id, 'StockCero', @Asunto, @Mensaje, @Cantidad);
    COMMIT TRAN

    SELECT @Id AS Id, @Asunto AS Asunto, @Mensaje AS Mensaje, @Cantidad AS CantidadProductos;
END

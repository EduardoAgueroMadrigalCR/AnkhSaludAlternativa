-- RF-18 / RF-20: verificacion periodica (la dispara el servicio de fondo de la API o el boton "Verificar ahora")
CREATE PROCEDURE [dbo].[VerificarInventario]
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Creadas INT = 0, @Habilitados INT = 0;

    -- Stock bajo el minimo: una alerta abierta por producto
    INSERT INTO [dbo].[AlertasInventario] (Id, Tipo, Destino, IdProducto, Mensaje)
    SELECT NEWID(), 'StockBajo', 'Inventario', p.Id,
           CONCAT('Reabastecer "', p.Nombre, '": quedan ', p.Stock, ' unidades (minimo ', p.StockMinimo, ')')
    FROM [dbo].[Productos] p
    WHERE p.Descontinuado = 0 AND p.Stock < p.StockMinimo
      AND NOT EXISTS (SELECT 1 FROM [dbo].[AlertasInventario] a
                      WHERE a.IdProducto = p.Id AND a.Tipo = 'StockBajo' AND a.Estado = 'Abierta');
    SET @Creadas = @@ROWCOUNT;

    -- RF-18 escenario 2: los productos dentro del rango normal no generan alerta (y se cierran las que ya no aplican)
    UPDATE a
    SET a.Estado = 'Resuelta', a.FechaResolucion = GETDATE()
    FROM [dbo].[AlertasInventario] a
    INNER JOIN [dbo].[Productos] p ON p.Id = a.IdProducto
    WHERE a.Tipo = 'StockBajo' AND a.Estado = 'Abierta'
      AND (p.Descontinuado = 1 OR p.Stock >= p.StockMinimo);

    -- RF-20 escenario 3: conteos ciclicos cuya fecha ya llego se habilitan y se avisa al encargado
    DECLARE @Habilitar TABLE (Id UNIQUEIDENTIFIER, Nombre VARCHAR(100));
    UPDATE [dbo].[ConteosProgramados]
    SET Estado = 'Habilitado', FechaHabilitado = GETDATE()
    OUTPUT inserted.Id, inserted.Nombre INTO @Habilitar
    WHERE Estado = 'Programado' AND FechaProgramada <= CAST(GETDATE() AS DATE);
    SET @Habilitados = @@ROWCOUNT;

    INSERT INTO [dbo].[AlertasInventario] (Id, Tipo, Destino, Mensaje)
    SELECT NEWID(), 'ConteoProgramado', 'Inventario',
           CONCAT('Inicio el conteo ciclico "', Nombre, '": ya puede registrar el conteo fisico')
    FROM @Habilitar;

    SELECT @Creadas AS AlertasStockCreadas, @Habilitados AS ConteosHabilitados;
END

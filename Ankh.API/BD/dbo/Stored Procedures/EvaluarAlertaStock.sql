-- La alerta de "sin stock" (StockCero) se cierra en cuanto el producto vuelve a tener unidades.
CREATE PROCEDURE [dbo].[EvaluarAlertaStock]
@IdProducto UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Stock INT, @Minimo INT, @Nombre VARCHAR(150), @Descontinuado BIT, @Msg VARCHAR(400);

    SELECT @Stock = Stock, @Minimo = StockMinimo, @Nombre = Nombre, @Descontinuado = Descontinuado
    FROM [dbo].[Productos] WHERE Id = @IdProducto;

    IF @Stock IS NULL RETURN;

    IF @Descontinuado = 0 AND @Stock < @Minimo
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM [dbo].[AlertasInventario]
                       WHERE IdProducto = @IdProducto AND Tipo = 'StockBajo' AND Estado = 'Abierta')
        BEGIN
            SET @Msg = CONCAT('Reabastecer "', @Nombre, '": quedan ', @Stock, ' unidades (minimo ', @Minimo, ')');
            INSERT INTO [dbo].[AlertasInventario] (Id, Tipo, Destino, IdProducto, Mensaje)
            VALUES (NEWID(), 'StockBajo', 'Inventario', @IdProducto, @Msg);
        END
    END
    ELSE
    BEGIN
        UPDATE [dbo].[AlertasInventario]
        SET Estado = 'Resuelta', FechaResolucion = GETDATE()
        WHERE IdProducto = @IdProducto AND Tipo = 'StockBajo' AND Estado = 'Abierta';
    END

    IF @Stock > 0 OR @Descontinuado = 1
        UPDATE [dbo].[AlertasInventario]
        SET Estado = 'Resuelta', FechaResolucion = GETDATE()
        WHERE IdProducto = @IdProducto AND Tipo = 'StockCero' AND Estado = 'Abierta';
END

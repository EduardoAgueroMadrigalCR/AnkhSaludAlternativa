-- RF-18 escenario 3: el nuevo umbral se aplica en la siguiente verificacion automatica
CREATE PROCEDURE [dbo].[ActualizarStockMinimo]
@IdProducto  UNIQUEIDENTIFIER,
@StockMinimo INT,
@IdUsuario   UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @StockMinimo IS NULL OR @StockMinimo < 0
        THROW 50125, N'El stock mínimo no puede ser negativo', 1;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Productos] WHERE Id = @IdProducto)
        THROW 50083, N'El producto no existe', 1;

    UPDATE [dbo].[Productos]
    SET StockMinimo = @StockMinimo, FechaModificacion = GETDATE(), UsuarioModifica = @IdUsuario
    WHERE Id = @IdProducto;

    INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle)
    VALUES (@IdUsuario, 'STOCK_MINIMO', LEFT(CONCAT(CAST(@IdProducto AS VARCHAR(36)), ' -> ', @StockMinimo), 300));
END

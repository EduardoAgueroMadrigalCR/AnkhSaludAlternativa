CREATE PROCEDURE [dbo].[ListarMovimientos]
@IdProducto UNIQUEIDENTIFIER = NULL,
@Top        INT = 200
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@Top) mv.Id, mv.Fecha, p.CodigoProducto, p.Nombre AS Producto, mv.Tipo, mv.Cantidad,
           mv.StockAnterior, mv.StockNuevo, mv.Motivo, mv.NumeroFactura, mv.Revertido, u.Nombre AS Usuario
    FROM [dbo].[MovimientosInventario] mv
    INNER JOIN [dbo].[Productos] p ON p.Id = mv.IdProducto
    LEFT JOIN [dbo].[Usuarios] u ON u.Id = mv.IdUsuario
    WHERE @IdProducto IS NULL OR mv.IdProducto = @IdProducto
    ORDER BY mv.Fecha DESC, mv.Id DESC;
END

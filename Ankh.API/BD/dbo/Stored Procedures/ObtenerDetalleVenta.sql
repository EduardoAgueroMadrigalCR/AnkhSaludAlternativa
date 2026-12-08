CREATE PROCEDURE [dbo].[ObtenerDetalleVenta]
@IdVenta UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.CodigoProducto, p.Nombre AS Producto, d.Cantidad, d.PrecioUnitario,
           CAST(d.Cantidad * d.PrecioUnitario AS DECIMAL(14,2)) AS Subtotal
    FROM [dbo].[VentasDetalle] d
    INNER JOIN [dbo].[Productos] p ON p.Id = d.IdProducto
    WHERE d.IdVenta = @IdVenta
    ORDER BY p.Nombre;
END

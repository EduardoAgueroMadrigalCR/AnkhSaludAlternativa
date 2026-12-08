CREATE PROCEDURE [dbo].[ReporteMovimientos]
@Desde DATE,
@Hasta DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT mv.Id, mv.Fecha, p.CodigoProducto, p.Nombre AS Producto, mv.Tipo,
           CASE WHEN mv.Tipo LIKE 'Ajuste%' THEN 'Ajuste'
                WHEN mv.Cantidad >= 0 THEN 'Entrada'
                ELSE 'Salida' END AS Clasificacion,
           mv.Cantidad, mv.StockAnterior, mv.StockNuevo, mv.Motivo, mv.NumeroFactura, mv.Revertido, u.Nombre AS Usuario
    FROM [dbo].[MovimientosInventario] mv
    INNER JOIN [dbo].[Productos] p ON p.Id = mv.IdProducto
    LEFT JOIN [dbo].[Usuarios] u ON u.Id = mv.IdUsuario
    WHERE mv.Fecha >= @Desde AND mv.Fecha < DATEADD(DAY, 1, CAST(@Hasta AS DATETIME))
    ORDER BY mv.Fecha, mv.Id;
END

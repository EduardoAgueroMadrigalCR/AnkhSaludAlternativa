-- 1) resumen, 2) productos mas vendidos, 3) comparativo mensual.
CREATE PROCEDURE [dbo].[ObtenerDashboardVentas]
@Desde DATE,
@Hasta DATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Fin DATETIME = DATEADD(DAY, 1, CAST(@Hasta AS DATETIME));

    SELECT COUNT(*) AS CantidadVentas,
           ISNULL(SUM(v.Total), 0) AS TotalVentas,
           ISNULL(AVG(v.Total), 0) AS TicketPromedio,
           ISNULL(SUM(v.MontoDescuento), 0) AS TotalDescuentos,
           ISNULL((SELECT SUM(d.Cantidad) FROM [dbo].[VentasDetalle] d
                   INNER JOIN [dbo].[Ventas] x ON x.Id = d.IdVenta
                   WHERE x.Estado = 'Confirmada' AND x.Fecha >= @Desde AND x.Fecha < @Fin), 0) AS UnidadesVendidas
    FROM [dbo].[Ventas] v
    WHERE v.Estado = 'Confirmada' AND v.Fecha >= @Desde AND v.Fecha < @Fin;

    SELECT TOP 10 p.CodigoProducto, p.Nombre AS Producto, SUM(d.Cantidad) AS Unidades,
           CAST(SUM(d.Cantidad * d.PrecioUnitario) AS DECIMAL(14,2)) AS Monto
    FROM [dbo].[VentasDetalle] d
    INNER JOIN [dbo].[Ventas] v ON v.Id = d.IdVenta
    INNER JOIN [dbo].[Productos] p ON p.Id = d.IdProducto
    WHERE v.Estado = 'Confirmada' AND v.Fecha >= @Desde AND v.Fecha < @Fin
    GROUP BY p.CodigoProducto, p.Nombre
    ORDER BY SUM(d.Cantidad) DESC, p.Nombre;

    SELECT YEAR(v.Fecha) AS Anio, MONTH(v.Fecha) AS Mes, COUNT(*) AS Cantidad, SUM(v.Total) AS Total
    FROM [dbo].[Ventas] v
    WHERE v.Estado = 'Confirmada' AND v.Fecha >= @Desde AND v.Fecha < @Fin
    GROUP BY YEAR(v.Fecha), MONTH(v.Fecha)
    ORDER BY YEAR(v.Fecha), MONTH(v.Fecha);
END

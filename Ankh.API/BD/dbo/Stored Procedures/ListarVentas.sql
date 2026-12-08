CREATE PROCEDURE [dbo].[ListarVentas]
@Desde  DATE = NULL,
@Hasta  DATE = NULL,
@Estado VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT v.Id, v.Numero, v.Fecha, v.Cliente, v.ClienteDocumento, v.Subtotal, v.PorcentajeDescuento, v.MontoDescuento,
           v.Total, v.Estado,
           f.Id AS IdFactura, f.Numero AS NumeroFactura, f.Estado AS EstadoFactura, f.Fecha AS FechaFactura
    FROM [dbo].[Ventas] v
    OUTER APPLY (SELECT TOP 1 Id, Numero, Estado, Fecha FROM [dbo].[Facturas] x WHERE x.IdVenta = v.Id ORDER BY x.Fecha DESC) f
    WHERE (@Desde IS NULL OR v.Fecha >= @Desde)
      AND (@Hasta IS NULL OR v.Fecha < DATEADD(DAY, 1, CAST(@Hasta AS DATETIME)))
      AND (@Estado IS NULL OR v.Estado = @Estado)
    ORDER BY v.Fecha DESC;
END

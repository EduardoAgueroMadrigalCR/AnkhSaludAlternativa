-- RF-23: ordenes (ingresos de mercaderia) del proveedor, con rango de fechas opcional
CREATE PROCEDURE [dbo].[ObtenerHistorialProveedor]
@IdProveedor UNIQUEIDENTIFIER,
@Desde       DATE = NULL,
@Hasta       DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[Proveedores] WHERE Id = @IdProveedor)
        THROW 50102, N'El proveedor no existe', 1;

    SELECT i.Id, i.Numero, i.Fecha, pr.CodigoProducto, pr.Nombre AS Producto, i.Cantidad, i.PrecioCompra,
           CAST(i.Cantidad * i.PrecioCompra AS DECIMAL(14,2)) AS Monto,
           CASE i.Estado WHEN 'Registrada' THEN 'Cumplida' ELSE 'Anulada' END AS Estado
    FROM [dbo].[Ingresos] i
    INNER JOIN [dbo].[Productos] pr ON pr.Id = i.IdProducto
    WHERE i.IdProveedor = @IdProveedor
      AND (@Desde IS NULL OR i.Fecha >= @Desde)
      AND (@Hasta IS NULL OR i.Fecha < DATEADD(DAY, 1, CAST(@Hasta AS DATETIME)))
    ORDER BY i.Fecha DESC;
END

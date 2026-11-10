-- RF-15 escenario 1 y 2: comprobantes y historial de entradas (filtra por producto, proveedor y/o fechas)
CREATE PROCEDURE [dbo].[ListarIngresos]
@IdIngreso   UNIQUEIDENTIFIER = NULL,
@IdProducto  UNIQUEIDENTIFIER = NULL,
@IdProveedor UNIQUEIDENTIFIER = NULL,
@Desde       DATE = NULL,
@Hasta       DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT i.Id, i.Numero, i.Fecha, i.IdProveedor, pv.RazonSocial AS Proveedor,
           i.IdProducto, pr.CodigoProducto, pr.Nombre AS Producto, i.Cantidad, i.PrecioCompra,
           CAST(i.Cantidad * i.PrecioCompra AS DECIMAL(14,2)) AS Total, i.Estado,
           u.Nombre AS Responsable, i.FechaAnulacion, i.MotivoAnulacion
    FROM [dbo].[Ingresos] i
    INNER JOIN [dbo].[Proveedores] pv ON pv.Id = i.IdProveedor
    INNER JOIN [dbo].[Productos] pr ON pr.Id = i.IdProducto
    LEFT JOIN [dbo].[Usuarios] u ON u.Id = i.IdUsuario
    WHERE (@IdIngreso IS NULL OR i.Id = @IdIngreso)
      AND (@IdProducto IS NULL OR i.IdProducto = @IdProducto)
      AND (@IdProveedor IS NULL OR i.IdProveedor = @IdProveedor)
      AND (@Desde IS NULL OR i.Fecha >= @Desde)
      AND (@Hasta IS NULL OR i.Fecha < DATEADD(DAY, 1, CAST(@Hasta AS DATETIME)))
    ORDER BY i.Fecha DESC;
END

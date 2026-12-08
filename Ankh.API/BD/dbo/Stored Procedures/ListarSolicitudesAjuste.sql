CREATE PROCEDURE [dbo].[ListarSolicitudesAjuste]
@Estado VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.Id, s.IdProducto, p.CodigoProducto, p.Nombre AS Producto, s.Cantidad, s.Motivo,
           u.Nombre AS Solicitante, s.FechaSolicitud, s.Estado, s.FechaResolucion
    FROM [dbo].[SolicitudesAjuste] s
    INNER JOIN [dbo].[Productos] p ON p.Id = s.IdProducto
    LEFT JOIN [dbo].[Usuarios] u ON u.Id = s.IdSolicitante
    WHERE @Estado IS NULL OR s.Estado = @Estado
    ORDER BY CASE s.Estado WHEN 'Pendiente' THEN 0 ELSE 1 END, s.FechaSolicitud DESC;
END

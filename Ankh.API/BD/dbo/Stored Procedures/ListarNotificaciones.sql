CREATE PROCEDURE [dbo].[ListarNotificaciones]
@Estado VARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (200) n.Id, n.Tipo, n.Asunto, n.Mensaje, n.CantidadProductos, n.CorreoEnviado, n.FechaCreacion,
           n.Leida, n.FechaLectura, u.Nombre AS UsuarioLee
    FROM [dbo].[NotificacionesInventario] n
    LEFT JOIN [dbo].[Usuarios] u ON u.Id = n.IdUsuarioLee
    WHERE @Estado IS NULL
       OR (@Estado = 'NoLeida' AND n.Leida = 0)
       OR (@Estado = 'Leida' AND n.Leida = 1)
    ORDER BY n.FechaCreacion DESC;
END

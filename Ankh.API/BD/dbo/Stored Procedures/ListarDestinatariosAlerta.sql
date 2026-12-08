CREATE PROCEDURE [dbo].[ListarDestinatariosAlerta]
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.Nombre, u.CorreoElectronico
    FROM [dbo].[Usuarios] u INNER JOIN [dbo].[Roles] r ON r.Id = u.IdRol
    WHERE u.Activo = 1
      AND (r.Nombre = 'Encargado de Inventario'
           OR (r.Nombre = 'Administrador' AND NOT EXISTS (SELECT 1 FROM [dbo].[Usuarios] x INNER JOIN [dbo].[Roles] rx ON rx.Id = x.IdRol
                                                           WHERE x.Activo = 1 AND rx.Nombre = 'Encargado de Inventario')));
END

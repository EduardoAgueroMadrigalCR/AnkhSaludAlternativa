-- Devuelve dos conjuntos: la ficha y las marcas que suministra
CREATE PROCEDURE [dbo].[ObtenerProveedorPorId]
@Id UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, RazonSocial, IdentificacionTributaria, ContactoNombre, Telefono, Correo, Direccion, Ubicacion
    FROM [dbo].[Proveedores] WHERE Id = @Id;

    SELECT m.Id, m.Nombre
    FROM [dbo].[ProveedoresMarcas] pm
    INNER JOIN [dbo].[Marcas] m ON m.Id = pm.IdMarca
    WHERE pm.IdProveedor = @Id
    ORDER BY m.Nombre;
END

-- RF-22: filtra por texto, marca y/o ubicacion (los criterios se combinan).
-- Relevancia = cantidad de compras cumplidas (solo de la marca filtrada, si se eligio una), luego orden alfabetico.
CREATE PROCEDURE [dbo].[BuscarProveedores]
@Texto     VARCHAR(150)     = NULL,
@IdMarca   UNIQUEIDENTIFIER = NULL,
@Ubicacion VARCHAR(100)     = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.Id, p.RazonSocial, p.IdentificacionTributaria, p.ContactoNombre, p.Telefono, p.Correo, p.Direccion, p.Ubicacion,
           STUFF((SELECT ', ' + m.Nombre
                  FROM [dbo].[ProveedoresMarcas] pm
                  INNER JOIN [dbo].[Marcas] m ON m.Id = pm.IdMarca
                  WHERE pm.IdProveedor = p.Id
                  ORDER BY m.Nombre
                  FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS Marcas,
           (SELECT COUNT(*)
            FROM [dbo].[Ingresos] i
            INNER JOIN [dbo].[Productos] pr ON pr.Id = i.IdProducto
            WHERE i.IdProveedor = p.Id AND i.Estado = 'Registrada'
              AND (@IdMarca IS NULL OR pr.IdMarca = @IdMarca)) AS Compras
    FROM [dbo].[Proveedores] p
    WHERE (@Texto IS NULL OR p.RazonSocial LIKE '%' + @Texto + '%' OR p.IdentificacionTributaria LIKE '%' + @Texto + '%')
      AND (@IdMarca IS NULL OR EXISTS (SELECT 1 FROM [dbo].[ProveedoresMarcas] pm WHERE pm.IdProveedor = p.Id AND pm.IdMarca = @IdMarca))
      AND (@Ubicacion IS NULL OR p.Ubicacion LIKE '%' + @Ubicacion + '%')
    ORDER BY Compras DESC, p.RazonSocial;
END

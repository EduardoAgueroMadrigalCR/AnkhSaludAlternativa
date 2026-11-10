CREATE PROCEDURE [dbo].[ListarConteosProgramados]
@Estado VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT cp.Id, cp.Nombre, cp.FechaProgramada, cp.IdCategoria,
           ISNULL(c.Nombre, 'Todo el inventario') AS Categoria, cp.Estado, cp.FechaHabilitado
    FROM [dbo].[ConteosProgramados] cp
    LEFT JOIN [dbo].[Categorias] c ON c.Id = cp.IdCategoria
    WHERE @Estado IS NULL OR cp.Estado = @Estado
    ORDER BY cp.FechaProgramada DESC;
END

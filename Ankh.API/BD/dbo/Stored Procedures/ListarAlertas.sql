CREATE PROCEDURE [dbo].[ListarAlertas]
@Estado  VARCHAR(20) = 'Abierta',
@Destino VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, Tipo, Destino, IdProducto, Mensaje, Estado, FechaCreacion
    FROM [dbo].[AlertasInventario]
    WHERE (@Estado IS NULL OR Estado = @Estado) AND (@Destino IS NULL OR Destino = @Destino)
    ORDER BY FechaCreacion DESC;
END

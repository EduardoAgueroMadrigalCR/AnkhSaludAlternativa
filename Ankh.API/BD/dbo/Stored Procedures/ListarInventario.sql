CREATE PROCEDURE [dbo].[ListarInventario]
@SoloBajoMinimo BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.Id, p.CodigoProducto, p.Nombre, m.Nombre AS Marca, c.Nombre AS Categoria,
           p.Stock, p.StockMinimo, p.Descontinuado,
           CAST(CASE WHEN p.Stock < p.StockMinimo THEN 1 ELSE 0 END AS BIT) AS BajoMinimo
    FROM [dbo].[Productos] p
    INNER JOIN [dbo].[Marcas] m ON m.Id = p.IdMarca
    INNER JOIN [dbo].[Categorias] c ON c.Id = p.IdCategoria
    WHERE @SoloBajoMinimo = 0 OR p.Stock < p.StockMinimo
    ORDER BY p.Nombre;
END

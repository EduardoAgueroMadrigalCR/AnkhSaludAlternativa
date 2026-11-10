-- RF-20 escenario 3: habilita el formulario con los productos del periodo (conteo "ciego": no muestra el stock del sistema)
CREATE PROCEDURE [dbo].[ObtenerProductosConteo]
@IdConteoProgramado UNIQUEIDENTIFIER = NULL,
@IdCategoria        UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @IdConteoProgramado IS NOT NULL
    BEGIN
        DECLARE @Estado VARCHAR(20), @CategoriaConteo UNIQUEIDENTIFIER;
        SELECT @Estado = Estado, @CategoriaConteo = IdCategoria FROM [dbo].[ConteosProgramados] WHERE Id = @IdConteoProgramado;
        IF @Estado IS NULL OR @Estado <> 'Habilitado'
            THROW 50143, N'El conteo programado no está habilitado', 1;
        SET @IdCategoria = @CategoriaConteo;
    END

    SELECT p.Id, p.CodigoProducto, p.Nombre, m.Nombre AS Marca, c.Nombre AS Categoria
    FROM [dbo].[Productos] p
    INNER JOIN [dbo].[Marcas] m ON m.Id = p.IdMarca
    INNER JOIN [dbo].[Categorias] c ON c.Id = p.IdCategoria
    WHERE p.Descontinuado = 0 AND (@IdCategoria IS NULL OR p.IdCategoria = @IdCategoria)
    ORDER BY p.Nombre;
END

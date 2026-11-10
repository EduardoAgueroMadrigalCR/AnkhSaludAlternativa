-- RF-20 escenario 3: programa un conteo ciclico (por categoria o de todo el inventario)
CREATE PROCEDURE [dbo].[ProgramarConteo]
@Nombre          VARCHAR(100),
@FechaProgramada DATE,
@IdCategoria     UNIQUEIDENTIFIER = NULL,
@IdUsuario       UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NULLIF(LTRIM(RTRIM(@Nombre)), '') IS NULL
        THROW 50142, N'El nombre del conteo es obligatorio', 1;
    IF @FechaProgramada IS NULL OR @FechaProgramada < CAST(GETDATE() AS DATE)
        THROW 50142, N'La fecha programada no puede ser anterior a hoy', 1;
    IF @IdCategoria IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].[Categorias] WHERE Id = @IdCategoria)
        THROW 50075, N'La categoría no existe', 1;

    DECLARE @Id UNIQUEIDENTIFIER = NEWID();
    INSERT INTO [dbo].[ConteosProgramados] (Id, Nombre, FechaProgramada, IdCategoria, UsuarioCrea)
    VALUES (@Id, @Nombre, @FechaProgramada, @IdCategoria, @IdUsuario);

    SELECT @Id AS Id;
END

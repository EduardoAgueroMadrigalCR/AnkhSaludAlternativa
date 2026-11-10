-- RF-21
CREATE PROCEDURE [dbo].[CrearProveedor]
@RazonSocial              VARCHAR(150),
@IdentificacionTributaria VARCHAR(30),
@ContactoNombre           VARCHAR(100) = NULL,
@Telefono                 VARCHAR(30),
@Correo                   VARCHAR(150),
@Direccion                VARCHAR(250) = NULL,
@Ubicacion                VARCHAR(100) = NULL,
@Marcas                   VARCHAR(MAX) = NULL,   -- ids de marcas separados por coma
@IdUsuario                UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@RazonSocial)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@IdentificacionTributaria)), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@Telefono)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@Correo)), '') IS NULL
        THROW 50100, N'Complete la razón social, la identificación tributaria y los datos de contacto (teléfono y correo)', 1;

    -- RF-21 escenario 2
    IF EXISTS (SELECT 1 FROM [dbo].[Proveedores] WHERE IdentificacionTributaria = @IdentificacionTributaria)
        THROW 50101, N'El proveedor ya está registrado', 1;

    DECLARE @Id UNIQUEIDENTIFIER = NEWID();
    BEGIN TRAN
        INSERT INTO [dbo].[Proveedores]
            (Id, RazonSocial, IdentificacionTributaria, ContactoNombre, Telefono, Correo, Direccion, Ubicacion, UsuarioCrea)
        VALUES
            (@Id, @RazonSocial, @IdentificacionTributaria, @ContactoNombre, @Telefono, @Correo, @Direccion, @Ubicacion, @IdUsuario);

        IF NULLIF(LTRIM(RTRIM(@Marcas)), '') IS NOT NULL
            INSERT INTO [dbo].[ProveedoresMarcas] (IdProveedor, IdMarca)
            SELECT DISTINCT @Id, m.Id
            FROM STRING_SPLIT(@Marcas, ',') s
            INNER JOIN [dbo].[Marcas] m ON m.Id = TRY_CAST(LTRIM(RTRIM(s.value)) AS UNIQUEIDENTIFIER);

        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle)
        VALUES (@IdUsuario, 'CREAR_PROVEEDOR', LEFT(@RazonSocial, 300));
    COMMIT TRAN

    SELECT @Id AS Id;
END

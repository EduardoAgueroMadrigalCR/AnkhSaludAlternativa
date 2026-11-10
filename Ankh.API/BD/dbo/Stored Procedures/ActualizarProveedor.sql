-- RF-21 escenario 3: la ficha se actualiza; el historial de compras queda intacto (las compras apuntan al Id del proveedor)
CREATE PROCEDURE [dbo].[ActualizarProveedor]
@Id             UNIQUEIDENTIFIER,
@RazonSocial    VARCHAR(150),
@ContactoNombre VARCHAR(100) = NULL,
@Telefono       VARCHAR(30),
@Correo         VARCHAR(150),
@Direccion      VARCHAR(250) = NULL,
@Ubicacion      VARCHAR(100) = NULL,
@Marcas         VARCHAR(MAX) = NULL,   -- NULL = no cambiar; '' = quitar todas
@IdUsuario      UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM [dbo].[Proveedores] WHERE Id = @Id)
        THROW 50102, N'El proveedor no existe', 1;
    IF NULLIF(LTRIM(RTRIM(@RazonSocial)), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(@Telefono)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@Correo)), '') IS NULL
        THROW 50100, N'Complete la razón social, la identificación tributaria y los datos de contacto (teléfono y correo)', 1;

    BEGIN TRAN
        UPDATE [dbo].[Proveedores]
        SET RazonSocial = @RazonSocial, ContactoNombre = @ContactoNombre, Telefono = @Telefono, Correo = @Correo,
            Direccion = @Direccion, Ubicacion = @Ubicacion, FechaModificacion = GETDATE(), UsuarioModifica = @IdUsuario
        WHERE Id = @Id;

        IF @Marcas IS NOT NULL
        BEGIN
            DELETE FROM [dbo].[ProveedoresMarcas] WHERE IdProveedor = @Id;
            IF NULLIF(LTRIM(RTRIM(@Marcas)), '') IS NOT NULL
                INSERT INTO [dbo].[ProveedoresMarcas] (IdProveedor, IdMarca)
            SELECT DISTINCT @Id, m.Id
            FROM STRING_SPLIT(@Marcas, ',') s
            INNER JOIN [dbo].[Marcas] m ON m.Id = TRY_CAST(LTRIM(RTRIM(s.value)) AS UNIQUEIDENTIFIER);
        END

        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle)
        VALUES (@IdUsuario, 'ACTUALIZAR_PROVEEDOR', LEFT(@RazonSocial, 300));
    COMMIT TRAN
END

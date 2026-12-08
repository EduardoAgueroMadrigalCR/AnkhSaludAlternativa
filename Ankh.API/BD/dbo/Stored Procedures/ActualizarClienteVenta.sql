CREATE PROCEDURE [dbo].[ActualizarClienteVenta]
@IdVenta          UNIQUEIDENTIFIER,
@ClienteDocumento VARCHAR(30),
@ClienteNombre    VARCHAR(150) = NULL,
@ClienteCorreo    VARCHAR(150) = NULL,
@IdUsuario        UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET @ClienteDocumento = NULLIF(LTRIM(RTRIM(@ClienteDocumento)), '');
    SET @ClienteNombre    = NULLIF(LTRIM(RTRIM(@ClienteNombre)), '');
    SET @ClienteCorreo    = NULLIF(LTRIM(RTRIM(@ClienteCorreo)), '');

    IF NOT EXISTS (SELECT 1 FROM [dbo].[Ventas] WHERE Id = @IdVenta)
        THROW 50133, N'La venta no existe', 1;
    IF @ClienteDocumento IS NULL
        THROW 50160, N'Complete los datos obligatorios del cliente (documento de identificación) antes de generar la factura', 1;

    UPDATE [dbo].[Ventas]
    SET ClienteDocumento = @ClienteDocumento,
        ClienteNombre = ISNULL(@ClienteNombre, ClienteNombre),
        ClienteCorreo = ISNULL(@ClienteCorreo, ClienteCorreo),
        Cliente = ISNULL(@ClienteNombre, Cliente)
    WHERE Id = @IdVenta;

    INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle)
    SELECT @IdUsuario, 'ACTUALIZAR_CLIENTE_VENTA', Numero FROM [dbo].[Ventas] WHERE Id = @IdVenta;
END

-- RF-16 escenario 3: el administrador aprueba (se aplica el ajuste) o rechaza
CREATE PROCEDURE [dbo].[ResolverSolicitudAjuste]
@IdSolicitud UNIQUEIDENTIFIER,
@Aprobar     BIT,
@IdUsuario   UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Estado VARCHAR(20), @IdProducto UNIQUEIDENTIFIER, @Cantidad INT, @Motivo VARCHAR(300), @MotivoMov VARCHAR(300);
    SELECT @Estado = Estado, @IdProducto = IdProducto, @Cantidad = Cantidad, @Motivo = Motivo
    FROM [dbo].[SolicitudesAjuste] WHERE Id = @IdSolicitud;

    IF @Estado IS NULL
        THROW 50123, N'La solicitud no existe', 1;
    IF @Estado <> 'Pendiente'
        THROW 50124, N'La solicitud ya fue resuelta', 1;

    BEGIN TRAN
        IF @Aprobar = 1
        BEGIN
            SET @MotivoMov = LEFT(CONCAT(@Motivo, ' (aprobado por administrador)'), 300);
            EXEC [dbo].[RegistrarMovimientoInventario] @IdProducto, 'AjusteManual', @Cantidad, @MotivoMov, @IdSolicitud, @IdUsuario;
        END

        UPDATE [dbo].[SolicitudesAjuste]
        SET Estado = CASE WHEN @Aprobar = 1 THEN 'Aprobada' ELSE 'Rechazada' END,
            IdResolutor = @IdUsuario, FechaResolucion = GETDATE()
        WHERE Id = @IdSolicitud;
    COMMIT TRAN
END

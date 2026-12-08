CREATE PROCEDURE [dbo].[MarcarNotificacionEnviada]
@Id      UNIQUEIDENTIFIER,
@Enviado BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [dbo].[NotificacionesInventario] SET CorreoEnviado = @Enviado WHERE Id = @Id;
END

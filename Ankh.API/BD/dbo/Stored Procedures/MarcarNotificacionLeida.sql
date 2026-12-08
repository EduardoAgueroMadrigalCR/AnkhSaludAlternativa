CREATE PROCEDURE [dbo].[MarcarNotificacionLeida]
@Id        UNIQUEIDENTIFIER,
@IdUsuario UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[NotificacionesInventario] WHERE Id = @Id)
        THROW 50170, N'La notificación no existe', 1;

    UPDATE [dbo].[NotificacionesInventario]
    SET Leida = 1, FechaLectura = GETDATE(), IdUsuarioLee = @IdUsuario
    WHERE Id = @Id AND Leida = 0;

    IF @@ROWCOUNT > 0
        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle) VALUES (@IdUsuario, 'LEER_NOTIFICACION', CAST(@Id AS VARCHAR(40)));
END

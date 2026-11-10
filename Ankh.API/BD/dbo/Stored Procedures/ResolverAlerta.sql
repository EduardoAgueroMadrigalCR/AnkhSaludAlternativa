CREATE PROCEDURE [dbo].[ResolverAlerta]
@IdAlerta  UNIQUEIDENTIFIER,
@IdUsuario UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM [dbo].[AlertasInventario] WHERE Id = @IdAlerta)
        THROW 50150, N'La alerta no existe', 1;

    UPDATE [dbo].[AlertasInventario]
    SET Estado = 'Resuelta', FechaResolucion = GETDATE(), IdUsuarioResuelve = @IdUsuario
    WHERE Id = @IdAlerta AND Estado = 'Abierta';
END

-- Unico punto por donde cambia el stock. Se llama DENTRO de la transaccion del procedimiento que lo usa.
CREATE PROCEDURE [dbo].[RegistrarMovimientoInventario]
@IdProducto    UNIQUEIDENTIFIER,
@Tipo          VARCHAR(30),
@Cantidad      INT,                 -- positivo suma, negativo resta
@Motivo        VARCHAR(300) = NULL,
@IdReferencia  UNIQUEIDENTIFIER = NULL,
@IdUsuario     UNIQUEIDENTIFIER = NULL,
@NumeroFactura VARCHAR(30) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Anterior INT, @Nuevo INT, @Nombre VARCHAR(150), @Msg NVARCHAR(400);

    SELECT @Anterior = Stock, @Nombre = Nombre
    FROM [dbo].[Productos] WITH (UPDLOCK, ROWLOCK) WHERE Id = @IdProducto;

    IF @Anterior IS NULL
        THROW 50083, N'El producto no existe', 1;

    SET @Nuevo = @Anterior + @Cantidad;
    IF @Nuevo < 0
    BEGIN
        SET @Msg = CONCAT(N'Stock insuficiente para "', @Nombre, N'". Disponible: ', @Anterior);
        THROW 50120, @Msg, 1;
    END

    UPDATE [dbo].[Productos]
    SET Stock = @Nuevo, FechaModificacion = GETDATE(), UsuarioModifica = @IdUsuario
    WHERE Id = @IdProducto;

    INSERT INTO [dbo].[MovimientosInventario]
        (IdProducto, Tipo, Cantidad, StockAnterior, StockNuevo, Motivo, IdReferencia, NumeroFactura, IdUsuario)
    VALUES
        (@IdProducto, @Tipo, @Cantidad, @Anterior, @Nuevo, @Motivo, @IdReferencia, @NumeroFactura, @IdUsuario);

    EXEC [dbo].[EvaluarAlertaStock] @IdProducto;
END

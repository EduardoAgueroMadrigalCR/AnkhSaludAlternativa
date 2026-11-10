-- RF-15 escenario 3: anula el comprobante dentro del plazo permitido, revierte el stock y lo marca como anulado
CREATE PROCEDURE [dbo].[AnularIngreso]
@IdIngreso UNIQUEIDENTIFIER,
@Motivo    VARCHAR(300),
@IdUsuario UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@Motivo)), '') IS NULL
        THROW 50112, N'Indique el motivo de la anulación', 1;

    DECLARE @Estado VARCHAR(20), @Fecha DATETIME, @Cantidad INT, @IdProducto UNIQUEIDENTIFIER, @Numero VARCHAR(20);
    SELECT @Estado = Estado, @Fecha = Fecha, @Cantidad = Cantidad, @IdProducto = IdProducto, @Numero = Numero
    FROM [dbo].[Ingresos] WHERE Id = @IdIngreso;

    IF @Estado IS NULL
        THROW 50113, N'El comprobante no existe', 1;
    IF @Estado = 'Anulada'
        THROW 50114, N'El comprobante ya está anulado', 1;

    DECLARE @Horas INT = ISNULL([dbo].[fn_Config]('HorasAnulacionIngreso'), 24);
    IF DATEADD(HOUR, @Horas, @Fecha) < GETDATE()
    BEGIN
        DECLARE @MsgPlazo NVARCHAR(300) = CONCAT(N'El plazo para anular este comprobante venció (máximo ', @Horas, N' horas desde su registro)');
        THROW 50115, @MsgPlazo, 1;
    END

    DECLARE @StockActual INT = (SELECT Stock FROM [dbo].[Productos] WITH (UPDLOCK) WHERE Id = @IdProducto);
    IF @StockActual < @Cantidad
        THROW 50116, N'No se puede anular: parte de las unidades ya salió del inventario (el stock actual es menor a la cantidad ingresada)', 1;

    DECLARE @Delta INT = -@Cantidad, @MotivoMov VARCHAR(300) = CONCAT('Anulacion de ', @Numero, ': ', @Motivo);
    BEGIN TRAN
        EXEC [dbo].[RegistrarMovimientoInventario] @IdProducto, 'AnulacionIngreso', @Delta, @MotivoMov, @IdIngreso, @IdUsuario;

        UPDATE [dbo].[MovimientosInventario] SET Revertido = 1 WHERE IdReferencia = @IdIngreso AND Tipo = 'Ingreso';
        UPDATE [dbo].[Ingresos]
        SET Estado = 'Anulada', FechaAnulacion = GETDATE(), MotivoAnulacion = @Motivo, IdUsuarioAnula = @IdUsuario
        WHERE Id = @IdIngreso;

        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle) VALUES (@IdUsuario, 'ANULAR_INGRESO', @Numero);
    COMMIT TRAN
END

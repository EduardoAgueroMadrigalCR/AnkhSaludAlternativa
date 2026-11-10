-- RF-17 escenario 3 / RF-19 escenario 2: la anulacion restituye las unidades al inventario (y anula su factura)
CREATE PROCEDURE [dbo].[AnularVenta]
@IdVenta   UNIQUEIDENTIFIER,
@Motivo    VARCHAR(300) = NULL,
@IdUsuario UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Estado VARCHAR(20), @Numero VARCHAR(20);
    SELECT @Estado = Estado, @Numero = Numero FROM [dbo].[Ventas] WHERE Id = @IdVenta;

    IF @Estado IS NULL
        THROW 50133, N'La venta no existe', 1;
    IF @Estado = 'Anulada'
        THROW 50134, N'La venta ya está anulada', 1;

    IF NULLIF(LTRIM(RTRIM(@Motivo)), '') IS NULL SET @Motivo = 'Venta anulada';

    DECLARE @IdProducto UNIQUEIDENTIFIER, @Cantidad INT, @MotivoMov VARCHAR(300) = LEFT(CONCAT('Anulacion de ', @Numero, ': ', @Motivo), 300);
    BEGIN TRAN
        DECLARE cur CURSOR LOCAL STATIC FORWARD_ONLY FOR
            SELECT IdProducto, Cantidad FROM [dbo].[VentasDetalle] WHERE IdVenta = @IdVenta;
        OPEN cur;
        FETCH NEXT FROM cur INTO @IdProducto, @Cantidad;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            EXEC [dbo].[RegistrarMovimientoInventario] @IdProducto, 'ReversionVenta', @Cantidad, @MotivoMov, @IdVenta, @IdUsuario;
            FETCH NEXT FROM cur INTO @IdProducto, @Cantidad;
        END
        CLOSE cur; DEALLOCATE cur;

        UPDATE [dbo].[MovimientosInventario] SET Revertido = 1 WHERE IdReferencia = @IdVenta AND Tipo = 'Venta';
        UPDATE [dbo].[Ventas]
        SET Estado = 'Anulada', FechaAnulacion = GETDATE(), MotivoAnulacion = @Motivo, IdUsuarioAnula = @IdUsuario
        WHERE Id = @IdVenta;
        UPDATE [dbo].[Facturas]
        SET Estado = 'Anulada', FechaAnulacion = GETDATE(), MotivoAnulacion = @Motivo
        WHERE IdVenta = @IdVenta AND Estado = 'Emitida';

        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle) VALUES (@IdUsuario, 'ANULAR_VENTA', @Numero);
    COMMIT TRAN
END

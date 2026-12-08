CREATE PROCEDURE [dbo].[AnularFactura]
@IdFactura UNIQUEIDENTIFIER,
@Motivo    VARCHAR(300) = NULL,
@IdUsuario UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Estado VARCHAR(20), @IdVenta UNIQUEIDENTIFIER, @Numero VARCHAR(20), @Fecha DATETIME, @Total DECIMAL(14,2),
            @MotivoFinal VARCHAR(300), @Horas INT, @MensajePlazo NVARCHAR(400);
    SELECT @Estado = Estado, @IdVenta = IdVenta, @Numero = Numero, @Fecha = Fecha, @Total = Total
    FROM [dbo].[Facturas] WHERE Id = @IdFactura;

    IF @Estado IS NULL
        THROW 50136, N'La factura no existe', 1;
    IF @Estado = 'Anulada'
        THROW 50137, N'La factura ya está anulada', 1;

    SET @Motivo = NULLIF(LTRIM(RTRIM(@Motivo)), '');
    IF @Motivo IS NULL
        THROW 50161, N'Debe indicar el motivo de la anulación antes de continuar', 1;

    SET @Horas = ISNULL([dbo].[fn_Config]('HorasAnulacionFactura'), 24);
    IF DATEDIFF(MINUTE, @Fecha, GETDATE()) > @Horas * 60
    BEGIN
        SET @MensajePlazo = CONCAT(N'La factura tiene más de ', @Horas, N' horas de emitida y ya no puede anularse. Genere una nota de crédito');
        THROW 50162, @MensajePlazo, 1;
    END

    SET @MotivoFinal = LEFT(CONCAT('Factura ', @Numero, ' anulada: ', @Motivo), 300);

    BEGIN TRAN
        -- restituye el inventario (AnularVenta tambien marca la factura como Anulada)
        EXEC [dbo].[AnularVenta] @IdVenta, @MotivoFinal, @IdUsuario;

        INSERT INTO [dbo].[RegistroContable] (Tipo, Documento, Monto, Detalle, IdUsuario)
        VALUES ('Anulacion', @Numero, -@Total, @MotivoFinal, @IdUsuario);

        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle) VALUES (@IdUsuario, 'ANULAR_FACTURA', @Numero);
    COMMIT TRAN
END

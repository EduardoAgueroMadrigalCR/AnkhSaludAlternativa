-- RF-19 escenario 2: al anular la factura se revierten los movimientos de inventario asociados
CREATE PROCEDURE [dbo].[AnularFactura]
@IdFactura UNIQUEIDENTIFIER,
@Motivo    VARCHAR(300) = NULL,
@IdUsuario UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Estado VARCHAR(20), @IdVenta UNIQUEIDENTIFIER, @Numero VARCHAR(20), @MotivoFinal VARCHAR(300);
    SELECT @Estado = Estado, @IdVenta = IdVenta, @Numero = Numero FROM [dbo].[Facturas] WHERE Id = @IdFactura;

    IF @Estado IS NULL
        THROW 50136, N'La factura no existe', 1;
    IF @Estado = 'Anulada'
        THROW 50137, N'La factura ya está anulada', 1;

    SET @MotivoFinal = LEFT(CONCAT('Factura ', @Numero, ' anulada', CASE WHEN NULLIF(LTRIM(RTRIM(@Motivo)), '') IS NULL THEN '' ELSE ': ' + @Motivo END), 300);
    EXEC [dbo].[AnularVenta] @IdVenta, @MotivoFinal, @IdUsuario;
END

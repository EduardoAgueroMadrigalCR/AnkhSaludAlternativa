-- vincula los movimientos de inventario a su numero y valida lo facturado.
-- @ItemsJson (opcional): [{"idProducto":"...","cantidad":2,"precioUnitario":100}] ; si es NULL se factura lo vendido
CREATE PROCEDURE [dbo].[EmitirFactura]
@IdVenta   UNIQUEIDENTIFIER,
@ItemsJson NVARCHAR(MAX) = NULL,
@IdUsuario UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Estado VARCHAR(20), @NumeroVenta VARCHAR(20), @Documento VARCHAR(30), @NombreCliente VARCHAR(150),
            @CorreoCliente VARCHAR(150), @Cliente VARCHAR(150), @Porcentaje DECIMAL(5,2);
    SELECT @Estado = Estado, @NumeroVenta = Numero, @Documento = ClienteDocumento, @NombreCliente = ClienteNombre,
           @CorreoCliente = ClienteCorreo, @Cliente = Cliente, @Porcentaje = PorcentajeDescuento
    FROM [dbo].[Ventas] WHERE Id = @IdVenta;

    IF @Estado IS NULL
        THROW 50133, N'La venta no existe', 1;
    IF @Estado = 'Anulada'
        THROW 50134, N'La venta está anulada: no se puede facturar', 1;
    IF EXISTS (SELECT 1 FROM [dbo].[Facturas] WHERE IdVenta = @IdVenta AND Estado = 'Emitida')
        THROW 50135, N'La venta ya tiene una factura emitida', 1;
    IF NULLIF(LTRIM(RTRIM(@Documento)), '') IS NULL
        THROW 50160, N'Complete los datos obligatorios del cliente (documento de identificación) antes de generar la factura', 1;

    DECLARE @Items TABLE (IdProducto UNIQUEIDENTIFIER NOT NULL, Cantidad INT NOT NULL, PrecioUnitario DECIMAL(12,2) NOT NULL);
    IF @ItemsJson IS NULL
        INSERT INTO @Items SELECT IdProducto, SUM(Cantidad), MAX(PrecioUnitario) FROM [dbo].[VentasDetalle] WHERE IdVenta = @IdVenta GROUP BY IdProducto;
    ELSE
    BEGIN
        INSERT INTO @Items
        SELECT x.IdProducto, SUM(x.Cantidad), MAX(ISNULL(x.Precio, p.Precio))
        FROM (SELECT TRY_CAST(JSON_VALUE([value], '$.idProducto') AS UNIQUEIDENTIFIER) AS IdProducto,
                     TRY_CAST(JSON_VALUE([value], '$.cantidad') AS INT) AS Cantidad,
                     TRY_CAST(JSON_VALUE([value], '$.precioUnitario') AS DECIMAL(12,2)) AS Precio
              FROM OPENJSON(@ItemsJson)) x
        INNER JOIN [dbo].[Productos] p ON p.Id = x.IdProducto
        WHERE x.Cantidad IS NOT NULL AND x.Cantidad > 0
        GROUP BY x.IdProducto;

        IF NOT EXISTS (SELECT 1 FROM @Items)
            THROW 50130, N'La factura no tiene productos válidos', 1;
    END

    DECLARE @IdFactura UNIQUEIDENTIFIER = NEWID(), @Numero VARCHAR(20), @Subtotal DECIMAL(14,2), @Descuento DECIMAL(14,2),
            @Total DECIMAL(14,2), @Inconsistente BIT = 0, @Detalle NVARCHAR(1500), @Msg VARCHAR(400);

    SELECT @Subtotal = SUM(Cantidad * PrecioUnitario) FROM @Items;
    SET @Descuento = ROUND(@Subtotal * ISNULL(@Porcentaje, 0) / 100.0, 2);
    SET @Total = @Subtotal - @Descuento;

    BEGIN TRAN
        INSERT INTO [dbo].[Facturas] (Id, IdVenta, IdUsuario, ClienteDocumento, ClienteNombre, ClienteCorreo,
                                      Subtotal, PorcentajeDescuento, MontoDescuento, Total)
        VALUES (@IdFactura, @IdVenta, @IdUsuario, LTRIM(RTRIM(@Documento)), ISNULL(@NombreCliente, @Cliente), @CorreoCliente,
                @Subtotal, ISNULL(@Porcentaje, 0), @Descuento, @Total);
        SELECT @Numero = Numero FROM [dbo].[Facturas] WHERE Id = @IdFactura;

        INSERT INTO [dbo].[FacturasDetalle] (IdFactura, IdProducto, Cantidad, PrecioUnitario)
        SELECT @IdFactura, IdProducto, Cantidad, PrecioUnitario FROM @Items;

        UPDATE [dbo].[MovimientosInventario] SET NumeroFactura = @Numero WHERE IdReferencia = @IdVenta AND Tipo = 'Venta';

        DECLARE @Mov TABLE (IdProducto UNIQUEIDENTIFIER, Cantidad INT);
        INSERT INTO @Mov SELECT IdProducto, SUM(ABS(Cantidad)) FROM [dbo].[MovimientosInventario]
                         WHERE IdReferencia = @IdVenta AND Tipo = 'Venta' GROUP BY IdProducto;

        SET @Detalle = STUFF((SELECT '; ' + ISNULL(p.Nombre, 'producto') + ': facturado ' + CAST(ISNULL(f.Cantidad, 0) AS VARCHAR(10))
                                    + ', inventario ' + CAST(ISNULL(m.Cantidad, 0) AS VARCHAR(10))
                              FROM @Items f
                              FULL OUTER JOIN @Mov m ON m.IdProducto = f.IdProducto
                              INNER JOIN [dbo].[Productos] p ON p.Id = ISNULL(f.IdProducto, m.IdProducto)
                              WHERE ISNULL(f.Cantidad, 0) <> ISNULL(m.Cantidad, 0)
                              FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '');

        IF @Detalle IS NOT NULL
        BEGIN
            SET @Inconsistente = 1;
            SET @Msg = LEFT(CONCAT('Inconsistencia en ', @Numero, ' (venta ', @NumeroVenta, '): ', @Detalle), 400);
            INSERT INTO [dbo].[AlertasInventario] (Id, Tipo, Destino, Mensaje)
            VALUES (NEWID(), 'InconsistenciaFactura', 'Administrador', @Msg);
        END

        INSERT INTO [dbo].[RegistroContable] (Tipo, Documento, Monto, Detalle, IdUsuario)
        VALUES ('Emision', @Numero, @Total, LEFT(CONCAT('Factura emitida de la venta ', @NumeroVenta), 300), @IdUsuario);

        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle) VALUES (@IdUsuario, 'EMITIR_FACTURA', @Numero);
    COMMIT TRAN

    SELECT @IdFactura AS Id, @Numero AS Numero, @Total AS Total, @Inconsistente AS Inconsistencia;
END

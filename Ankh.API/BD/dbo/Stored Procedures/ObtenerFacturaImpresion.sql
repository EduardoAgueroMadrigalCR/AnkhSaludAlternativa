-- y NO toca el inventario (solo cuenta la reimpresion y la deja en bitacora).
-- Devuelve dos conjuntos de resultados: encabezado y lineas.
CREATE PROCEDURE [dbo].[ObtenerFacturaImpresion]
@IdFactura UNIQUEIDENTIFIER,
@Copia     BIT = 0,
@IdUsuario UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Numero VARCHAR(20);
    SELECT @Numero = Numero FROM [dbo].[Facturas] WHERE Id = @IdFactura;
    IF @Numero IS NULL
        THROW 50136, N'La factura no existe', 1;

    IF @Copia = 1
    BEGIN
        UPDATE [dbo].[Facturas] SET Reimpresiones = Reimpresiones + 1 WHERE Id = @IdFactura;
        INSERT INTO [dbo].[Bitacora] (IdUsuario, Accion, Detalle) VALUES (@IdUsuario, 'REIMPRIMIR_FACTURA', @Numero);
    END

    SELECT f.Id, f.Numero, f.Fecha, f.Estado, f.MotivoAnulacion, v.Numero AS NumeroVenta,
           f.ClienteDocumento, f.ClienteNombre, f.ClienteCorreo,
           f.Subtotal, f.PorcentajeDescuento, f.MontoDescuento, f.Total, f.Reimpresiones,
           CAST(@Copia AS BIT) AS EsCopia
    FROM [dbo].[Facturas] f INNER JOIN [dbo].[Ventas] v ON v.Id = f.IdVenta
    WHERE f.Id = @IdFactura;

    SELECT p.CodigoProducto, p.Nombre AS Producto, d.Cantidad, d.PrecioUnitario,
           CAST(d.Cantidad * d.PrecioUnitario AS DECIMAL(14,2)) AS Subtotal
    FROM [dbo].[FacturasDetalle] d INNER JOIN [dbo].[Productos] p ON p.Id = d.IdProducto
    WHERE d.IdFactura = @IdFactura
    ORDER BY p.Nombre;
END

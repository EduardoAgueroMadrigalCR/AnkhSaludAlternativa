using Abstracciones.DA;
using Abstracciones.Excepciones;
using Abstracciones.Flujo;
using Abstracciones.Modelos;
using System.Text.Json;

namespace Flujo
{
    public class VentaFlujo : IVentaFlujo
    {
        private readonly IVentaDA _ventaDA;
        private readonly IInventarioFlujo _inventarioFlujo;

        public VentaFlujo(IVentaDA ventaDA, IInventarioFlujo inventarioFlujo)
        {
            _ventaDA = ventaDA;
            _inventarioFlujo = inventarioFlujo;
        }

        public async Task<VentaResultado> ConfirmarAsync(VentaConfirmar venta, string? cliente, Guid? idUsuario, bool esAdministrador, bool esPersonalVentas)
        {
            if (venta.Items == null || venta.Items.Count == 0)
                throw new ReglaNegocioException(400, "La venta no tiene productos");

            if (venta.PorcentajeDescuento != 0 && !esPersonalVentas)
                throw new ReglaNegocioException(403, "Solo el personal de ventas puede aplicar descuentos");

            venta.ClienteDocumento = venta.ClienteDocumento?.Trim();
            venta.ClienteNombre = venta.ClienteNombre?.Trim();
            venta.ClienteCorreo = venta.ClienteCorreo?.Trim();

            var itemsJson = SerializarItems(venta.Items);
            var resultado = await _ventaDA.ConfirmarAsync(itemsJson, cliente, idUsuario, venta, esAdministrador);

            if (venta.EmitirFactura)
            {
                var factura = await _ventaDA.EmitirFacturaAsync(resultado.Id, null, idUsuario);
                resultado.IdFactura = factura.Id;
                resultado.NumeroFactura = factura.Numero;
                resultado.Inconsistencia = factura.Inconsistencia;
            }

            await NotificarStockCriticoSinFallarAsync();
            return resultado;
        }

        public async Task<VentaTotales> CalcularAsync(VentaCalculo calculo, bool esAdministrador)
        {
            if (calculo.Items == null || calculo.Items.Count == 0)
                throw new ReglaNegocioException(400, "La venta no tiene productos");
            return await _ventaDA.CalcularAsync(SerializarItems(calculo.Items), calculo.PorcentajeDescuento, esAdministrador);
        }

        public async Task ActualizarClienteAsync(Guid idVenta, ClienteActualizar cliente, Guid? idUsuario)
        {
            cliente.ClienteDocumento = cliente.ClienteDocumento?.Trim();
            cliente.ClienteNombre = cliente.ClienteNombre?.Trim();
            cliente.ClienteCorreo = cliente.ClienteCorreo?.Trim();
            await _ventaDA.ActualizarClienteAsync(idVenta, cliente, idUsuario);
        }

        public async Task AnularAsync(Guid idVenta, string? motivo, Guid? idUsuario)
            => await _ventaDA.AnularAsync(idVenta, motivo?.Trim(), idUsuario);

        public async Task<FacturaResultado> EmitirFacturaAsync(Guid idVenta, FacturaEmitir? factura, Guid? idUsuario)
        {
            string? itemsJson = null;
            if (factura?.Items != null && factura.Items.Count > 0)
                itemsJson = JsonSerializer.Serialize(factura.Items.Select(i => new { idProducto = i.IdProducto, cantidad = i.Cantidad, precioUnitario = i.PrecioUnitario }));
            return await _ventaDA.EmitirFacturaAsync(idVenta, itemsJson, idUsuario);
        }

        public async Task AnularFacturaAsync(Guid idFactura, string? motivo, Guid? idUsuario)
            => await _ventaDA.AnularFacturaAsync(idFactura, motivo?.Trim(), idUsuario);

        public async Task<FacturaImpresion> ObtenerFacturaImpresionAsync(Guid idFactura, bool copia, Guid? idUsuario)
            => await _ventaDA.ObtenerFacturaImpresionAsync(idFactura, copia, idUsuario);

        public async Task<IEnumerable<Venta>> ListarAsync(DateTime? desde, DateTime? hasta, string? estado)
        {
            if (desde.HasValue && hasta.HasValue && desde.Value.Date > hasta.Value.Date)
                throw new ReglaNegocioException(400, "La fecha inicial no puede ser posterior a la fecha final");
            return await _ventaDA.ListarAsync(desde, hasta, string.IsNullOrWhiteSpace(estado) ? null : estado);
        }

        public async Task<IEnumerable<VentaDetalleLinea>> ObtenerDetalleAsync(Guid idVenta)
            => await _ventaDA.ObtenerDetalleAsync(idVenta);

        private static string SerializarItems(IEnumerable<VentaItem> items)
            => JsonSerializer.Serialize(items.Select(i => new { idProducto = i.IdProducto, cantidad = i.Cantidad }));

        private async Task NotificarStockCriticoSinFallarAsync()
        {
            try { await _inventarioFlujo.NotificarStockCriticoAsync(); }
            catch { /* la verificación periódica lo reintentará */ }
        }
    }
}

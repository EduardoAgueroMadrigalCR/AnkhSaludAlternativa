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

        public VentaFlujo(IVentaDA ventaDA)
        {
            _ventaDA = ventaDA;
        }

        // RF-17: confirma la venta (descuenta stock) y, si se pide, emite la factura (RF-19)
        public async Task<VentaResultado> ConfirmarAsync(VentaConfirmar venta, string? cliente, Guid? idUsuario)
        {
            if (venta.Items == null || venta.Items.Count == 0)
                throw new ReglaNegocioException(400, "La venta no tiene productos");

            var itemsJson = JsonSerializer.Serialize(venta.Items.Select(i => new { idProducto = i.IdProducto, cantidad = i.Cantidad }));
            var resultado = await _ventaDA.ConfirmarAsync(itemsJson, cliente, idUsuario);

            if (venta.EmitirFactura)
            {
                var factura = await _ventaDA.EmitirFacturaAsync(resultado.Id, null, idUsuario);
                resultado.IdFactura = factura.Id;
                resultado.NumeroFactura = factura.Numero;
                resultado.Inconsistencia = factura.Inconsistencia;
            }
            return resultado;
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

        public async Task<IEnumerable<Venta>> ListarAsync(DateTime? desde, DateTime? hasta, string? estado)
        {
            if (desde.HasValue && hasta.HasValue && desde.Value.Date > hasta.Value.Date)
                throw new ReglaNegocioException(400, "La fecha inicial no puede ser posterior a la fecha final");
            return await _ventaDA.ListarAsync(desde, hasta, string.IsNullOrWhiteSpace(estado) ? null : estado);
        }

        public async Task<IEnumerable<VentaDetalleLinea>> ObtenerDetalleAsync(Guid idVenta)
            => await _ventaDA.ObtenerDetalleAsync(idVenta);
    }
}

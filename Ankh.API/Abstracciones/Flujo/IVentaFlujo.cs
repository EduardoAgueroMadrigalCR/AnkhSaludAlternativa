using Abstracciones.Modelos;

namespace Abstracciones.Flujo
{
    public interface IVentaFlujo
    {
        Task<VentaResultado> ConfirmarAsync(VentaConfirmar venta, string? cliente, Guid? idUsuario, bool esAdministrador, bool esPersonalVentas);
        Task<VentaTotales> CalcularAsync(VentaCalculo calculo, bool esAdministrador);
        Task ActualizarClienteAsync(Guid idVenta, ClienteActualizar cliente, Guid? idUsuario);
        Task AnularAsync(Guid idVenta, string? motivo, Guid? idUsuario);
        Task<FacturaResultado> EmitirFacturaAsync(Guid idVenta, FacturaEmitir? factura, Guid? idUsuario);
        Task AnularFacturaAsync(Guid idFactura, string? motivo, Guid? idUsuario);
        Task<FacturaImpresion> ObtenerFacturaImpresionAsync(Guid idFactura, bool copia, Guid? idUsuario);
        Task<IEnumerable<Venta>> ListarAsync(DateTime? desde, DateTime? hasta, string? estado);
        Task<IEnumerable<VentaDetalleLinea>> ObtenerDetalleAsync(Guid idVenta);
    }
}

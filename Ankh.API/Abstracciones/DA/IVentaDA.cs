using Abstracciones.Modelos;

namespace Abstracciones.DA
{
    public interface IVentaDA
    {
        Task<VentaResultado> ConfirmarAsync(string itemsJson, string? cliente, Guid? idUsuario);
        Task AnularAsync(Guid idVenta, string? motivo, Guid? idUsuario);
        Task<FacturaResultado> EmitirFacturaAsync(Guid idVenta, string? itemsJson, Guid? idUsuario);
        Task AnularFacturaAsync(Guid idFactura, string? motivo, Guid? idUsuario);
        Task<IEnumerable<Venta>> ListarAsync(DateTime? desde, DateTime? hasta, string? estado);
        Task<IEnumerable<VentaDetalleLinea>> ObtenerDetalleAsync(Guid idVenta);
    }
}

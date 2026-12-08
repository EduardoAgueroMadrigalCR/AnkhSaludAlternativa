using Abstracciones.Modelos;
using Microsoft.AspNetCore.Mvc;

namespace Abstracciones.API
{
    public interface IVentaController
    {
        Task<IActionResult> ConfirmarAsync([FromBody] VentaConfirmar venta);
        Task<IActionResult> CalcularAsync([FromBody] VentaCalculo calculo);
        Task<IActionResult> ListarAsync([FromQuery] DateTime? desde, [FromQuery] DateTime? hasta, [FromQuery] string? estado);
        Task<IActionResult> ObtenerDetalleAsync([FromRoute] Guid id);
        Task<IActionResult> ActualizarClienteAsync([FromRoute] Guid id, [FromBody] ClienteActualizar cliente);
        Task<IActionResult> AnularAsync([FromRoute] Guid id, [FromBody] AnulacionRequest solicitud);
        Task<IActionResult> EmitirFacturaAsync([FromRoute] Guid id, [FromBody] FacturaEmitir? factura);
        Task<IActionResult> ImprimirFacturaAsync([FromRoute] Guid id, [FromQuery] bool copia);
        Task<IActionResult> AnularFacturaAsync([FromRoute] Guid id, [FromBody] AnulacionRequest solicitud);
    }
}

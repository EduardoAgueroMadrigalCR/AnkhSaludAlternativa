using Abstracciones.Modelos;
using Microsoft.AspNetCore.Mvc;

namespace Abstracciones.API
{
    public interface IVentaController
    {
        Task<IActionResult> ConfirmarAsync([FromBody] VentaConfirmar venta);
        Task<IActionResult> ListarAsync([FromQuery] DateTime? desde, [FromQuery] DateTime? hasta, [FromQuery] string? estado);
        Task<IActionResult> ObtenerDetalleAsync([FromRoute] Guid id);
        Task<IActionResult> AnularAsync([FromRoute] Guid id, [FromBody] AnulacionRequest solicitud);
        Task<IActionResult> EmitirFacturaAsync([FromRoute] Guid id, [FromBody] FacturaEmitir? factura);
        Task<IActionResult> AnularFacturaAsync([FromRoute] Guid id, [FromBody] AnulacionRequest solicitud);
    }
}

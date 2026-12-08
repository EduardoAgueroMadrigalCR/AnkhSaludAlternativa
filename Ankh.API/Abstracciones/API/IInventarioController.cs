using Abstracciones.Modelos;
using Microsoft.AspNetCore.Mvc;

namespace Abstracciones.API
{
    public interface IInventarioController
    {
        Task<IActionResult> ListarAsync([FromQuery] bool soloBajoMinimo);
        Task<IActionResult> ActualizarStockMinimoAsync([FromRoute] Guid id, [FromBody] StockMinimoActualizar solicitud);
        Task<IActionResult> AjustarAsync([FromBody] AjusteManualCrear ajuste);
        Task<IActionResult> ListarSolicitudesAsync([FromQuery] string? estado);
        Task<IActionResult> ResolverSolicitudAsync([FromRoute] Guid id, [FromBody] ResolverSolicitudRequest solicitud);
        Task<IActionResult> ListarAlertasAsync([FromQuery] string? estado);
        Task<IActionResult> ResolverAlertaAsync([FromRoute] Guid id);
        Task<IActionResult> VerificarAsync();
        Task<IActionResult> ListarNotificacionesAsync([FromQuery] string? estado);
        Task<IActionResult> LeerNotificacionAsync([FromRoute] Guid id);
        Task<IActionResult> ListarMovimientosAsync([FromQuery] Guid? idProducto);
        Task<IActionResult> ListarConteosAsync([FromQuery] string? estado);
        Task<IActionResult> ProgramarConteoAsync([FromBody] ConteoProgramar conteo);
        Task<IActionResult> ObtenerProductosConteoAsync([FromQuery] Guid? idConteo, [FromQuery] Guid? idCategoria);
        Task<IActionResult> RegistrarConteoAsync([FromBody] ConteoRegistrar conteo);
    }
}

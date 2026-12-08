using Abstracciones.API;
using Abstracciones.Flujo;
using Abstracciones.Modelos;
using API.Extensiones;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace API.Controllers
{
    [Authorize(Roles = "Administrador,Encargado de Inventario")]
    [ApiController]
    [Route("api/[controller]")]
    public class InventarioController : ControllerBase, IInventarioController
    {
        private readonly IInventarioFlujo _inventarioFlujo;

        public InventarioController(IInventarioFlujo inventarioFlujo)
        {
            _inventarioFlujo = inventarioFlujo;
        }

        [HttpGet]
        public async Task<IActionResult> ListarAsync([FromQuery] bool soloBajoMinimo)
            => Ok(await _inventarioFlujo.ListarAsync(soloBajoMinimo));

        [Authorize(Roles = "Administrador")]
        [HttpPut("{id:guid}/StockMinimo")]
        public async Task<IActionResult> ActualizarStockMinimoAsync([FromRoute] Guid id, [FromBody] StockMinimoActualizar solicitud)
        {
            await _inventarioFlujo.ActualizarStockMinimoAsync(id, solicitud.StockMinimo, User.ObtenerIdUsuario());
            return NoContent();
        }

        [HttpPost("Ajuste")]
        public async Task<IActionResult> AjustarAsync([FromBody] AjusteManualCrear ajuste)
            => Ok(await _inventarioFlujo.AjustarAsync(ajuste, User.IsInRole("Administrador"), User.ObtenerIdUsuario()));

        [HttpGet("Solicitudes")]
        public async Task<IActionResult> ListarSolicitudesAsync([FromQuery] string? estado)
            => Ok(await _inventarioFlujo.ListarSolicitudesAsync(estado));

        [Authorize(Roles = "Administrador")]
        [HttpPut("Solicitudes/{id:guid}/Resolver")]
        public async Task<IActionResult> ResolverSolicitudAsync([FromRoute] Guid id, [FromBody] ResolverSolicitudRequest solicitud)
        {
            await _inventarioFlujo.ResolverSolicitudAsync(id, solicitud.Aprobar, User.ObtenerIdUsuario());
            return NoContent();
        }

        // El encargado ve las alertas de inventario; el administrador ve todas (incluye discrepancias e inconsistencias)
        [HttpGet("Alertas")]
        public async Task<IActionResult> ListarAlertasAsync([FromQuery] string? estado = "Abierta")
            => Ok(await _inventarioFlujo.ListarAlertasAsync(estado, User.IsInRole("Administrador") ? null : "Inventario"));

        [HttpPut("Alertas/{id:guid}/Resolver")]
        public async Task<IActionResult> ResolverAlertaAsync([FromRoute] Guid id)
        {
            await _inventarioFlujo.ResolverAlertaAsync(id, User.ObtenerIdUsuario());
            return NoContent();
        }

        [HttpPost("Verificar")]
        public async Task<IActionResult> VerificarAsync() => Ok(await _inventarioFlujo.VerificarAsync());

        [HttpGet("Notificaciones")]
        public async Task<IActionResult> ListarNotificacionesAsync([FromQuery] string? estado)
            => Ok(await _inventarioFlujo.ListarNotificacionesAsync(estado));

        // Abrir la notificación la marca como leída y deja registro de quién y cuándo
        [HttpPut("Notificaciones/{id:guid}/Leer")]
        public async Task<IActionResult> LeerNotificacionAsync([FromRoute] Guid id)
        {
            await _inventarioFlujo.MarcarNotificacionLeidaAsync(id, User.ObtenerIdUsuario());
            return NoContent();
        }

        [HttpGet("Movimientos")]
        public async Task<IActionResult> ListarMovimientosAsync([FromQuery] Guid? idProducto)
            => Ok(await _inventarioFlujo.ListarMovimientosAsync(idProducto));

        [HttpGet("Conteos")]
        public async Task<IActionResult> ListarConteosAsync([FromQuery] string? estado)
            => Ok(await _inventarioFlujo.ListarConteosAsync(estado));

        [HttpPost("Conteos/Programar")]
        public async Task<IActionResult> ProgramarConteoAsync([FromBody] ConteoProgramar conteo)
        {
            var id = await _inventarioFlujo.ProgramarConteoAsync(conteo, User.ObtenerIdUsuario());
            return StatusCode(StatusCodes.Status201Created, new { id });
        }

        [HttpGet("Conteos/Productos")]
        public async Task<IActionResult> ObtenerProductosConteoAsync([FromQuery] Guid? idConteo, [FromQuery] Guid? idCategoria)
            => Ok(await _inventarioFlujo.ObtenerProductosConteoAsync(idConteo, idCategoria));

        [HttpPost("Conteos")]
        public async Task<IActionResult> RegistrarConteoAsync([FromBody] ConteoRegistrar conteo)
            => Ok(await _inventarioFlujo.RegistrarConteoAsync(conteo, User.ObtenerIdUsuario()));
    }
}

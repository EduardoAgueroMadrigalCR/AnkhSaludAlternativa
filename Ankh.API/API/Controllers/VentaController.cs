using Abstracciones.API;
using Abstracciones.Flujo;
using Abstracciones.Modelos;
using API.Extensiones;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace API.Controllers
{
    // RF-17 (ventas) y RF-19 (facturas)
    [ApiController]
    [Route("api/[controller]")]
    public class VentaController : ControllerBase, IVentaController
    {
        private readonly IVentaFlujo _ventaFlujo;

        public VentaController(IVentaFlujo ventaFlujo)
        {
            _ventaFlujo = ventaFlujo;
        }

        // RF-17: el pago del home (con o sin sesión) confirma la venta y descuenta el inventario
        [AllowAnonymous]
        [HttpPost("Confirmar")]
        public async Task<IActionResult> ConfirmarAsync([FromBody] VentaConfirmar venta)
        {
            var cliente = User.Identity?.IsAuthenticated == true ? User.ObtenerNombre() : "Invitado";
            var resultado = await _ventaFlujo.ConfirmarAsync(venta, cliente, User.ObtenerIdUsuarioOpcional());
            return Ok(resultado);
        }

        [Authorize(Roles = "Administrador,Vendedor")]
        [HttpGet]
        public async Task<IActionResult> ListarAsync([FromQuery] DateTime? desde, [FromQuery] DateTime? hasta, [FromQuery] string? estado)
            => Ok(await _ventaFlujo.ListarAsync(desde, hasta, estado));

        [Authorize(Roles = "Administrador,Vendedor")]
        [HttpGet("{id:guid}/Detalle")]
        public async Task<IActionResult> ObtenerDetalleAsync([FromRoute] Guid id)
            => Ok(await _ventaFlujo.ObtenerDetalleAsync(id));

        // RF-17 escenario 3
        [Authorize(Roles = "Administrador,Vendedor")]
        [HttpPut("{id:guid}/Anular")]
        public async Task<IActionResult> AnularAsync([FromRoute] Guid id, [FromBody] AnulacionRequest solicitud)
        {
            await _ventaFlujo.AnularAsync(id, solicitud.Motivo, User.ObtenerIdUsuario());
            return NoContent();
        }

        // RF-19
        [Authorize(Roles = "Administrador,Vendedor")]
        [HttpPost("{id:guid}/Factura")]
        public async Task<IActionResult> EmitirFacturaAsync([FromRoute] Guid id, [FromBody] FacturaEmitir? factura)
            => Ok(await _ventaFlujo.EmitirFacturaAsync(id, factura, User.ObtenerIdUsuario()));

        [Authorize(Roles = "Administrador,Vendedor")]
        [HttpPut("Facturas/{id:guid}/Anular")]
        public async Task<IActionResult> AnularFacturaAsync([FromRoute] Guid id, [FromBody] AnulacionRequest solicitud)
        {
            await _ventaFlujo.AnularFacturaAsync(id, solicitud.Motivo, User.ObtenerIdUsuario());
            return NoContent();
        }
    }
}

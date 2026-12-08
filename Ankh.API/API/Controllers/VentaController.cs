using Abstracciones.API;
using Abstracciones.Flujo;
using Abstracciones.Modelos;
using API.Extensiones;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace API.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class VentaController : ControllerBase, IVentaController
    {
        private readonly IVentaFlujo _ventaFlujo;

        public VentaController(IVentaFlujo ventaFlujo)
        {
            _ventaFlujo = ventaFlujo;
        }

        [AllowAnonymous]
        [HttpPost("Confirmar")]
        public async Task<IActionResult> ConfirmarAsync([FromBody] VentaConfirmar venta)
        {
            var cliente = User.Identity?.IsAuthenticated == true ? User.ObtenerNombre() : "Invitado";
            var esAdministrador = User.IsInRole("Administrador");
            var esPersonalVentas = esAdministrador || User.IsInRole("Vendedor");
            var resultado = await _ventaFlujo.ConfirmarAsync(venta, cliente, User.ObtenerIdUsuarioOpcional(), esAdministrador, esPersonalVentas);
            return Ok(resultado);
        }

        [Authorize(Roles = "Administrador,Vendedor")]
        [HttpPost("Calcular")]
        public async Task<IActionResult> CalcularAsync([FromBody] VentaCalculo calculo)
            => Ok(await _ventaFlujo.CalcularAsync(calculo, User.IsInRole("Administrador")));

        [Authorize(Roles = "Administrador,Vendedor")]
        [HttpGet]
        public async Task<IActionResult> ListarAsync([FromQuery] DateTime? desde, [FromQuery] DateTime? hasta, [FromQuery] string? estado)
            => Ok(await _ventaFlujo.ListarAsync(desde, hasta, estado));

        [Authorize(Roles = "Administrador,Vendedor")]
        [HttpGet("{id:guid}/Detalle")]
        public async Task<IActionResult> ObtenerDetalleAsync([FromRoute] Guid id)
            => Ok(await _ventaFlujo.ObtenerDetalleAsync(id));

        [Authorize(Roles = "Administrador,Vendedor")]
        [HttpPut("{id:guid}/Cliente")]
        public async Task<IActionResult> ActualizarClienteAsync([FromRoute] Guid id, [FromBody] ClienteActualizar cliente)
        {
            await _ventaFlujo.ActualizarClienteAsync(id, cliente, User.ObtenerIdUsuario());
            return NoContent();
        }

        [Authorize(Roles = "Administrador,Vendedor")]
        [HttpPut("{id:guid}/Anular")]
        public async Task<IActionResult> AnularAsync([FromRoute] Guid id, [FromBody] AnulacionRequest solicitud)
        {
            await _ventaFlujo.AnularAsync(id, solicitud.Motivo, User.ObtenerIdUsuario());
            return NoContent();
        }

        [Authorize(Roles = "Administrador,Vendedor")]
        [HttpPost("{id:guid}/Factura")]
        public async Task<IActionResult> EmitirFacturaAsync([FromRoute] Guid id, [FromBody] FacturaEmitir? factura)
            => Ok(await _ventaFlujo.EmitirFacturaAsync(id, factura, User.ObtenerIdUsuario()));

        [Authorize(Roles = "Administrador,Vendedor")]
        [HttpGet("Facturas/{id:guid}/Imprimir")]
        public async Task<IActionResult> ImprimirFacturaAsync([FromRoute] Guid id, [FromQuery] bool copia)
            => Ok(await _ventaFlujo.ObtenerFacturaImpresionAsync(id, copia, User.ObtenerIdUsuario()));

        [Authorize(Roles = "Administrador")]
        [HttpPut("Facturas/{id:guid}/Anular")]
        public async Task<IActionResult> AnularFacturaAsync([FromRoute] Guid id, [FromBody] AnulacionRequest solicitud)
        {
            await _ventaFlujo.AnularFacturaAsync(id, solicitud.Motivo, User.ObtenerIdUsuario());
            return NoContent();
        }
    }
}

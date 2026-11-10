using Abstracciones.API;
using Abstracciones.Flujo;
using Abstracciones.Modelos;
using API.Extensiones;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace API.Controllers
{
    // RF-21 (alta y edición: Administrador) · RF-22 y RF-23 (consulta: Administrador y Encargado de Inventario)
    [ApiController]
    [Route("api/[controller]")]
    public class ProveedorController : ControllerBase, IProveedorController
    {
        private readonly IProveedorFlujo _proveedorFlujo;

        public ProveedorController(IProveedorFlujo proveedorFlujo)
        {
            _proveedorFlujo = proveedorFlujo;
        }

        // RF-22
        [Authorize(Roles = "Administrador,Encargado de Inventario")]
        [HttpGet("Buscar")]
        public async Task<IActionResult> BuscarAsync([FromQuery] string? texto, [FromQuery] Guid? idMarca, [FromQuery] string? ubicacion)
            => Ok(await _proveedorFlujo.BuscarAsync(new ProveedorFiltro { Texto = texto, IdMarca = idMarca, Ubicacion = ubicacion }));

        [Authorize(Roles = "Administrador,Encargado de Inventario")]
        [HttpGet("{id:guid}")]
        public async Task<IActionResult> ObtenerPorIdAsync([FromRoute] Guid id)
            => Ok(await _proveedorFlujo.ObtenerPorIdAsync(id));

        // RF-21
        [Authorize(Roles = "Administrador")]
        [HttpPost]
        public async Task<IActionResult> CrearAsync([FromBody] ProveedorGuardar proveedor)
        {
            var id = await _proveedorFlujo.CrearAsync(proveedor, User.ObtenerIdUsuario());
            return StatusCode(StatusCodes.Status201Created, new { id });
        }

        [Authorize(Roles = "Administrador")]
        [HttpPut("{id:guid}")]
        public async Task<IActionResult> ActualizarAsync([FromRoute] Guid id, [FromBody] ProveedorGuardar proveedor)
        {
            await _proveedorFlujo.ActualizarAsync(id, proveedor, User.ObtenerIdUsuario());
            return NoContent();
        }

        // RF-23
        [Authorize(Roles = "Administrador,Encargado de Inventario")]
        [HttpGet("{id:guid}/Historial")]
        public async Task<IActionResult> ObtenerHistorialAsync([FromRoute] Guid id, [FromQuery] DateTime? desde, [FromQuery] DateTime? hasta)
            => Ok(await _proveedorFlujo.ObtenerHistorialAsync(id, desde, hasta));
    }
}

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
    public class IngresoController : ControllerBase, IIngresoController
    {
        private readonly IIngresoFlujo _ingresoFlujo;

        public IngresoController(IIngresoFlujo ingresoFlujo)
        {
            _ingresoFlujo = ingresoFlujo;
        }

        // (sin registrar nada); el cliente repite la llamada con ConfirmarRelacion=true.
        [Authorize(Roles = "Administrador")]
        [HttpPost]
        public async Task<IActionResult> RegistrarAsync([FromBody] IngresoCrear ingreso)
            => Ok(await _ingresoFlujo.RegistrarAsync(ingreso, User.ObtenerIdUsuario()));

        [Authorize(Roles = "Administrador,Encargado de Inventario")]
        [HttpGet]
        public async Task<IActionResult> ListarAsync([FromQuery] Guid? idProducto, [FromQuery] Guid? idProveedor,
                                                     [FromQuery] DateTime? desde, [FromQuery] DateTime? hasta)
            => Ok(await _ingresoFlujo.ListarAsync(new IngresoFiltro
            {
                IdProducto = idProducto, IdProveedor = idProveedor, Desde = desde, Hasta = hasta
            }));

        [Authorize(Roles = "Administrador,Encargado de Inventario")]
        [HttpGet("{id:guid}")]
        public async Task<IActionResult> ObtenerPorIdAsync([FromRoute] Guid id)
            => Ok(await _ingresoFlujo.ObtenerPorIdAsync(id));

        [Authorize(Roles = "Administrador")]
        [HttpPut("{id:guid}/Anular")]
        public async Task<IActionResult> AnularAsync([FromRoute] Guid id, [FromBody] AnulacionRequest solicitud)
        {
            await _ingresoFlujo.AnularAsync(id, solicitud.Motivo, User.ObtenerIdUsuario());
            return NoContent();
        }
    }
}

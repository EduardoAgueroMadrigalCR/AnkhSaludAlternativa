using Abstracciones.Modelos;
using Microsoft.AspNetCore.Mvc;

namespace Abstracciones.API
{
    public interface IIngresoController
    {
        Task<IActionResult> RegistrarAsync([FromBody] IngresoCrear ingreso);
        Task<IActionResult> ListarAsync([FromQuery] Guid? idProducto, [FromQuery] Guid? idProveedor, [FromQuery] DateTime? desde, [FromQuery] DateTime? hasta);
        Task<IActionResult> ObtenerPorIdAsync([FromRoute] Guid id);
        Task<IActionResult> AnularAsync([FromRoute] Guid id, [FromBody] AnulacionRequest solicitud);
    }
}

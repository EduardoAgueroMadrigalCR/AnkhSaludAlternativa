using Abstracciones.Modelos;
using Microsoft.AspNetCore.Mvc;

namespace Abstracciones.API
{
    public interface IProveedorController
    {
        Task<IActionResult> BuscarAsync([FromQuery] string? texto, [FromQuery] Guid? idMarca, [FromQuery] string? ubicacion);
        Task<IActionResult> ObtenerPorIdAsync([FromRoute] Guid id);
        Task<IActionResult> CrearAsync([FromBody] ProveedorGuardar proveedor);
        Task<IActionResult> ActualizarAsync([FromRoute] Guid id, [FromBody] ProveedorGuardar proveedor);
        Task<IActionResult> ObtenerHistorialAsync([FromRoute] Guid id, [FromQuery] DateTime? desde, [FromQuery] DateTime? hasta);
    }
}

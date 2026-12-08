using Abstracciones.API;
using Abstracciones.Flujo;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace API.Controllers
{
    // La dueña del negocio es el rol Administrador (el proyecto no tiene un rol "Gerente General")
    [Authorize(Roles = "Administrador")]
    [ApiController]
    [Route("api/[controller]")]
    public class ReporteController : ControllerBase, IReporteController
    {
        private readonly IReporteFlujo _reporteFlujo;

        public ReporteController(IReporteFlujo reporteFlujo)
        {
            _reporteFlujo = reporteFlujo;
        }

        [HttpGet("Dashboard")]
        public async Task<IActionResult> DashboardAsync([FromQuery] DateTime? desde, [FromQuery] DateTime? hasta)
            => Ok(await _reporteFlujo.ObtenerDashboardAsync(desde, hasta));

        [HttpGet("Movimientos")]
        public async Task<IActionResult> MovimientosAsync([FromQuery] DateTime? desde, [FromQuery] DateTime? hasta)
            => Ok(await _reporteFlujo.ReporteMovimientosAsync(desde, hasta));

        [HttpGet("Movimientos/Excel")]
        public async Task<IActionResult> MovimientosExcelAsync([FromQuery] DateTime? desde, [FromQuery] DateTime? hasta)
        {
            var archivo = await _reporteFlujo.GenerarExcelMovimientosAsync(desde, hasta);
            var nombre = $"Movimientos_{desde:yyyyMMdd}_{hasta:yyyyMMdd}.xlsx";
            return File(archivo, "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", nombre);
        }
    }
}

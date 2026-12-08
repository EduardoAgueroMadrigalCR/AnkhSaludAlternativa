using Microsoft.AspNetCore.Mvc;

namespace Abstracciones.API
{
    public interface IReporteController
    {
        Task<IActionResult> DashboardAsync([FromQuery] DateTime? desde, [FromQuery] DateTime? hasta);
        Task<IActionResult> MovimientosAsync([FromQuery] DateTime? desde, [FromQuery] DateTime? hasta);
        Task<IActionResult> MovimientosExcelAsync([FromQuery] DateTime? desde, [FromQuery] DateTime? hasta);
    }
}

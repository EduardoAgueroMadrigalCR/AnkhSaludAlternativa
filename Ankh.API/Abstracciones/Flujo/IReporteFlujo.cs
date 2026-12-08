using Abstracciones.Modelos;

namespace Abstracciones.Flujo
{
    public interface IReporteFlujo
    {
        Task<DashboardVentas> ObtenerDashboardAsync(DateTime? desde, DateTime? hasta);
        Task<IEnumerable<MovimientoInventario>> ReporteMovimientosAsync(DateTime? desde, DateTime? hasta);
        Task<byte[]> GenerarExcelMovimientosAsync(DateTime? desde, DateTime? hasta);
    }
}

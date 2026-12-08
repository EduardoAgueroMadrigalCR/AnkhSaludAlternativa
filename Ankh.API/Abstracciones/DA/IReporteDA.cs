using Abstracciones.Modelos;

namespace Abstracciones.DA
{
    public interface IReporteDA
    {
        Task<DashboardVentas> ObtenerDashboardAsync(DateTime desde, DateTime hasta);
        Task<IEnumerable<MovimientoInventario>> ReporteMovimientosAsync(DateTime desde, DateTime hasta);
    }
}

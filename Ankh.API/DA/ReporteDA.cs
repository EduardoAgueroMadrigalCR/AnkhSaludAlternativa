using Abstracciones.DA;
using Abstracciones.Modelos;
using Dapper;
using System.Data;
using System.Data.SqlClient;

namespace DA
{
    public class ReporteDA : IReporteDA
    {
        private const CommandType SP = CommandType.StoredProcedure;
        private readonly SqlConnection _sqlConnection;

        public ReporteDA(IRepositorioDapper repositorioDapper)
        {
            _sqlConnection = repositorioDapper.ObtenerRepositorioDapper();
        }

        public async Task<DashboardVentas> ObtenerDashboardAsync(DateTime desde, DateTime hasta)
        {
            using var multiple = await _sqlConnection.QueryMultipleAsync("[ObtenerDashboardVentas]",
                new { Desde = desde.Date, Hasta = hasta.Date }, commandType: SP);
            var resumen = await multiple.ReadSingleAsync<ResumenVentas>();
            var productos = (await multiple.ReadAsync<ProductoVendido>()).ToList();
            var mensual = (await multiple.ReadAsync<VentaMensual>()).ToList();
            return new DashboardVentas
            {
                Desde = desde.Date,
                Hasta = hasta.Date,
                Resumen = resumen,
                ProductosTop = productos,
                Mensual = mensual,
                SinDatos = resumen.CantidadVentas == 0
            };
        }

        public async Task<IEnumerable<MovimientoInventario>> ReporteMovimientosAsync(DateTime desde, DateTime hasta)
            => await _sqlConnection.QueryAsync<MovimientoInventario>("[ReporteMovimientos]",
                new { Desde = desde.Date, Hasta = hasta.Date }, commandType: SP);
    }
}

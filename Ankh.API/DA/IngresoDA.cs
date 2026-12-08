using Abstracciones.DA;
using Abstracciones.Modelos;
using Dapper;
using System.Data;
using System.Data.SqlClient;

namespace DA
{
    public class IngresoDA : IIngresoDA
    {
        private const CommandType SP = CommandType.StoredProcedure;
        private readonly SqlConnection _sqlConnection;

        public IngresoDA(IRepositorioDapper repositorioDapper)
        {
            _sqlConnection = repositorioDapper.ObtenerRepositorioDapper();
        }

        public async Task<IngresoResultado> RegistrarAsync(IngresoCrear i, Guid idUsuario)
            => await _sqlConnection.QuerySingleAsync<IngresoResultado>("[RegistrarIngreso]", new
            {
                i.IdProveedor, i.IdProducto, i.Cantidad, i.PrecioCompra, i.ConfirmarRelacion, IdUsuario = idUsuario
            }, commandType: SP);

        public async Task AnularAsync(Guid idIngreso, string? motivo, Guid idUsuario)
            => await _sqlConnection.ExecuteAsync("[AnularIngreso]",
                new { IdIngreso = idIngreso, Motivo = motivo, IdUsuario = idUsuario }, commandType: SP);

        public async Task<IEnumerable<Ingreso>> ListarAsync(IngresoFiltro f)
            => await _sqlConnection.QueryAsync<Ingreso>("[ListarIngresos]", new
            {
                IdIngreso = (Guid?)null, f.IdProducto, f.IdProveedor, f.Desde, f.Hasta
            }, commandType: SP);

        public async Task<Ingreso?> ObtenerPorIdAsync(Guid id)
        {
            var resultado = await _sqlConnection.QueryAsync<Ingreso>("[ListarIngresos]", new
            {
                IdIngreso = (Guid?)id, IdProducto = (Guid?)null, IdProveedor = (Guid?)null, Desde = (DateTime?)null, Hasta = (DateTime?)null
            }, commandType: SP);
            return resultado.FirstOrDefault();
        }
    }
}

using Abstracciones.DA;
using Abstracciones.Modelos;
using Dapper;
using System.Data;
using System.Data.SqlClient;

namespace DA
{
    public class ProveedorDA : IProveedorDA
    {
        private const CommandType SP = CommandType.StoredProcedure;
        private readonly SqlConnection _sqlConnection;

        public ProveedorDA(IRepositorioDapper repositorioDapper)
        {
            _sqlConnection = repositorioDapper.ObtenerRepositorioDapper();
        }

        private static string? MarcasCsv(ProveedorGuardar p) => p.Marcas == null ? null : string.Join(",", p.Marcas);

        public async Task<Guid> CrearAsync(ProveedorGuardar p, Guid idUsuario)
            => await _sqlConnection.ExecuteScalarAsync<Guid>("[CrearProveedor]", new
            {
                p.RazonSocial, p.IdentificacionTributaria, p.ContactoNombre, p.Telefono, p.Correo,
                p.Direccion, p.Ubicacion, Marcas = MarcasCsv(p), IdUsuario = idUsuario
            }, commandType: SP);

        public async Task ActualizarAsync(Guid id, ProveedorGuardar p, Guid idUsuario)
            => await _sqlConnection.ExecuteAsync("[ActualizarProveedor]", new
            {
                Id = id, p.RazonSocial, p.ContactoNombre, p.Telefono, p.Correo,
                p.Direccion, p.Ubicacion, Marcas = MarcasCsv(p), IdUsuario = idUsuario
            }, commandType: SP);

        public async Task<ProveedorDetalle?> ObtenerPorIdAsync(Guid id)
        {
            using var multiple = await _sqlConnection.QueryMultipleAsync("[ObtenerProveedorPorId]", new { Id = id }, commandType: SP);
            var proveedor = await multiple.ReadFirstOrDefaultAsync<ProveedorDetalle>();
            if (proveedor == null) return null;
            proveedor.Marcas = (await multiple.ReadAsync<Marca>()).ToList();
            return proveedor;
        }

        public async Task<IEnumerable<Proveedor>> BuscarAsync(ProveedorFiltro f)
            => await _sqlConnection.QueryAsync<Proveedor>("[BuscarProveedores]",
                new { f.Texto, f.IdMarca, f.Ubicacion }, commandType: SP);

        public async Task<IEnumerable<ProveedorOrden>> ObtenerHistorialAsync(Guid idProveedor, DateTime? desde, DateTime? hasta)
            => await _sqlConnection.QueryAsync<ProveedorOrden>("[ObtenerHistorialProveedor]",
                new { IdProveedor = idProveedor, Desde = desde, Hasta = hasta }, commandType: SP);
    }
}

using Abstracciones.DA;
using Abstracciones.Modelos;
using Dapper;
using System.Data;
using System.Data.SqlClient;

namespace DA
{
    public class VentaDA : IVentaDA
    {
        private const CommandType SP = CommandType.StoredProcedure;
        private readonly SqlConnection _sqlConnection;

        public VentaDA(IRepositorioDapper repositorioDapper)
        {
            _sqlConnection = repositorioDapper.ObtenerRepositorioDapper();
        }

        public async Task<VentaResultado> ConfirmarAsync(string itemsJson, string? cliente, Guid? idUsuario)
            => await _sqlConnection.QuerySingleAsync<VentaResultado>("[ConfirmarVenta]",
                new { ItemsJson = itemsJson, Cliente = cliente, IdUsuario = idUsuario }, commandType: SP);

        public async Task AnularAsync(Guid idVenta, string? motivo, Guid? idUsuario)
            => await _sqlConnection.ExecuteAsync("[AnularVenta]",
                new { IdVenta = idVenta, Motivo = motivo, IdUsuario = idUsuario }, commandType: SP);

        public async Task<FacturaResultado> EmitirFacturaAsync(Guid idVenta, string? itemsJson, Guid? idUsuario)
            => await _sqlConnection.QuerySingleAsync<FacturaResultado>("[EmitirFactura]",
                new { IdVenta = idVenta, ItemsJson = itemsJson, IdUsuario = idUsuario }, commandType: SP);

        public async Task AnularFacturaAsync(Guid idFactura, string? motivo, Guid? idUsuario)
            => await _sqlConnection.ExecuteAsync("[AnularFactura]",
                new { IdFactura = idFactura, Motivo = motivo, IdUsuario = idUsuario }, commandType: SP);

        public async Task<IEnumerable<Venta>> ListarAsync(DateTime? desde, DateTime? hasta, string? estado)
            => await _sqlConnection.QueryAsync<Venta>("[ListarVentas]",
                new { Desde = desde, Hasta = hasta, Estado = estado }, commandType: SP);

        public async Task<IEnumerable<VentaDetalleLinea>> ObtenerDetalleAsync(Guid idVenta)
            => await _sqlConnection.QueryAsync<VentaDetalleLinea>("[ObtenerDetalleVenta]", new { IdVenta = idVenta }, commandType: SP);
    }
}

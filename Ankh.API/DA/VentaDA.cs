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

        public async Task<VentaResultado> ConfirmarAsync(string itemsJson, string? cliente, Guid? idUsuario, VentaConfirmar datos, bool esAdministrador)
            => await _sqlConnection.QuerySingleAsync<VentaResultado>("[ConfirmarVenta]", new
            {
                ItemsJson = itemsJson,
                Cliente = cliente,
                IdUsuario = idUsuario,
                datos.ClienteDocumento,
                datos.ClienteNombre,
                datos.ClienteCorreo,
                datos.PorcentajeDescuento,
                EsAdministrador = esAdministrador,
                ExigirDocumento = datos.EmitirFactura
            }, commandType: SP);

        public async Task<VentaTotales> CalcularAsync(string itemsJson, decimal porcentajeDescuento, bool esAdministrador)
            => await _sqlConnection.QuerySingleAsync<VentaTotales>("[CalcularVenta]",
                new { ItemsJson = itemsJson, PorcentajeDescuento = porcentajeDescuento, EsAdministrador = esAdministrador }, commandType: SP);

        public async Task ActualizarClienteAsync(Guid idVenta, ClienteActualizar cliente, Guid? idUsuario)
            => await _sqlConnection.ExecuteAsync("[ActualizarClienteVenta]", new
            {
                IdVenta = idVenta,
                cliente.ClienteDocumento,
                cliente.ClienteNombre,
                cliente.ClienteCorreo,
                IdUsuario = idUsuario
            }, commandType: SP);

        public async Task AnularAsync(Guid idVenta, string? motivo, Guid? idUsuario)
            => await _sqlConnection.ExecuteAsync("[AnularVenta]",
                new { IdVenta = idVenta, Motivo = motivo, IdUsuario = idUsuario }, commandType: SP);

        public async Task<FacturaResultado> EmitirFacturaAsync(Guid idVenta, string? itemsJson, Guid? idUsuario)
            => await _sqlConnection.QuerySingleAsync<FacturaResultado>("[EmitirFactura]",
                new { IdVenta = idVenta, ItemsJson = itemsJson, IdUsuario = idUsuario }, commandType: SP);

        public async Task AnularFacturaAsync(Guid idFactura, string? motivo, Guid? idUsuario)
            => await _sqlConnection.ExecuteAsync("[AnularFactura]",
                new { IdFactura = idFactura, Motivo = motivo, IdUsuario = idUsuario }, commandType: SP);

        public async Task<FacturaImpresion> ObtenerFacturaImpresionAsync(Guid idFactura, bool copia, Guid? idUsuario)
        {
            using var multiple = await _sqlConnection.QueryMultipleAsync("[ObtenerFacturaImpresion]",
                new { IdFactura = idFactura, Copia = copia, IdUsuario = idUsuario }, commandType: SP);
            var factura = await multiple.ReadSingleAsync<FacturaImpresion>();
            factura.Lineas = (await multiple.ReadAsync<VentaDetalleLinea>()).ToList();
            return factura;
        }

        public async Task<IEnumerable<Venta>> ListarAsync(DateTime? desde, DateTime? hasta, string? estado)
            => await _sqlConnection.QueryAsync<Venta>("[ListarVentas]",
                new { Desde = desde, Hasta = hasta, Estado = estado }, commandType: SP);

        public async Task<IEnumerable<VentaDetalleLinea>> ObtenerDetalleAsync(Guid idVenta)
            => await _sqlConnection.QueryAsync<VentaDetalleLinea>("[ObtenerDetalleVenta]", new { IdVenta = idVenta }, commandType: SP);
    }
}

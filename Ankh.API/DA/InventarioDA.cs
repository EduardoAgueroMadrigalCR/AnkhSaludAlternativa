using Abstracciones.DA;
using Abstracciones.Modelos;
using Dapper;
using System.Data;
using System.Data.SqlClient;

namespace DA
{
    public class InventarioDA : IInventarioDA
    {
        private const CommandType SP = CommandType.StoredProcedure;
        private readonly SqlConnection _sqlConnection;

        public InventarioDA(IRepositorioDapper repositorioDapper)
        {
            _sqlConnection = repositorioDapper.ObtenerRepositorioDapper();
        }

        public async Task<IEnumerable<ProductoInventario>> ListarAsync(bool soloBajoMinimo)
            => await _sqlConnection.QueryAsync<ProductoInventario>("[ListarInventario]", new { SoloBajoMinimo = soloBajoMinimo }, commandType: SP);

        public async Task ActualizarStockMinimoAsync(Guid idProducto, int stockMinimo, Guid idUsuario)
            => await _sqlConnection.ExecuteAsync("[ActualizarStockMinimo]",
                new { IdProducto = idProducto, StockMinimo = stockMinimo, IdUsuario = idUsuario }, commandType: SP);

        public async Task<AjusteResultado> AjustarAsync(AjusteManualCrear a, bool esAdministrador, Guid idUsuario)
            => await _sqlConnection.QuerySingleAsync<AjusteResultado>("[AjustarStockManual]", new
            {
                a.IdProducto, a.Cantidad, a.Motivo, EsAdministrador = esAdministrador, IdUsuario = idUsuario
            }, commandType: SP);

        public async Task<IEnumerable<SolicitudAjuste>> ListarSolicitudesAsync(string? estado)
            => await _sqlConnection.QueryAsync<SolicitudAjuste>("[ListarSolicitudesAjuste]", new { Estado = estado }, commandType: SP);

        public async Task ResolverSolicitudAsync(Guid idSolicitud, bool aprobar, Guid idUsuario)
            => await _sqlConnection.ExecuteAsync("[ResolverSolicitudAjuste]",
                new { IdSolicitud = idSolicitud, Aprobar = aprobar, IdUsuario = idUsuario }, commandType: SP);

        public async Task<IEnumerable<AlertaInventario>> ListarAlertasAsync(string? estado, string? destino)
            => await _sqlConnection.QueryAsync<AlertaInventario>("[ListarAlertas]", new { Estado = estado, Destino = destino }, commandType: SP);

        public async Task ResolverAlertaAsync(Guid idAlerta, Guid idUsuario)
            => await _sqlConnection.ExecuteAsync("[ResolverAlerta]", new { IdAlerta = idAlerta, IdUsuario = idUsuario }, commandType: SP);

        public async Task<IEnumerable<MovimientoInventario>> ListarMovimientosAsync(Guid? idProducto, int top)
            => await _sqlConnection.QueryAsync<MovimientoInventario>("[ListarMovimientos]", new { IdProducto = idProducto, Top = top }, commandType: SP);

        public async Task<VerificacionResultado> VerificarAsync()
            => await _sqlConnection.QuerySingleAsync<VerificacionResultado>("[VerificarInventario]", commandType: SP);

        public async Task<NotificacionStockCritico?> VerificarStockCriticoAsync()
            => await _sqlConnection.QueryFirstOrDefaultAsync<NotificacionStockCritico>("[VerificarStockCritico]", commandType: SP);

        public async Task<IEnumerable<DestinatarioAlerta>> ListarDestinatariosAlertaAsync()
            => await _sqlConnection.QueryAsync<DestinatarioAlerta>("[ListarDestinatariosAlerta]", commandType: SP);

        public async Task MarcarNotificacionEnviadaAsync(Guid idNotificacion, bool enviado)
            => await _sqlConnection.ExecuteAsync("[MarcarNotificacionEnviada]", new { Id = idNotificacion, Enviado = enviado }, commandType: SP);

        public async Task<IEnumerable<NotificacionInventario>> ListarNotificacionesAsync(string? estado)
            => await _sqlConnection.QueryAsync<NotificacionInventario>("[ListarNotificaciones]", new { Estado = estado }, commandType: SP);

        public async Task MarcarNotificacionLeidaAsync(Guid idNotificacion, Guid idUsuario)
            => await _sqlConnection.ExecuteAsync("[MarcarNotificacionLeida]", new { Id = idNotificacion, IdUsuario = idUsuario }, commandType: SP);

        public async Task<Guid> ProgramarConteoAsync(ConteoProgramar c, Guid idUsuario)
            => await _sqlConnection.ExecuteScalarAsync<Guid>("[ProgramarConteo]", new
            {
                c.Nombre, FechaProgramada = c.FechaProgramada.Date, c.IdCategoria, IdUsuario = idUsuario
            }, commandType: SP);

        public async Task<IEnumerable<ConteoProgramado>> ListarConteosAsync(string? estado)
            => await _sqlConnection.QueryAsync<ConteoProgramado>("[ListarConteosProgramados]", new { Estado = estado }, commandType: SP);

        public async Task<IEnumerable<ProductoConteo>> ObtenerProductosConteoAsync(Guid? idConteoProgramado, Guid? idCategoria)
            => await _sqlConnection.QueryAsync<ProductoConteo>("[ObtenerProductosConteo]",
                new { IdConteoProgramado = idConteoProgramado, IdCategoria = idCategoria }, commandType: SP);

        public async Task<ConteoResultado> RegistrarConteoAsync(Guid? idConteoProgramado, string itemsJson, Guid idUsuario)
            => await _sqlConnection.QuerySingleAsync<ConteoResultado>("[RegistrarConteo]",
                new { IdConteoProgramado = idConteoProgramado, ItemsJson = itemsJson, IdUsuario = idUsuario }, commandType: SP);
    }
}

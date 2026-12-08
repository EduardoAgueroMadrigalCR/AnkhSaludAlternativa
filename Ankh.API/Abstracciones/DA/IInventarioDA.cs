using Abstracciones.Modelos;

namespace Abstracciones.DA
{
    public interface IInventarioDA
    {
        Task<IEnumerable<ProductoInventario>> ListarAsync(bool soloBajoMinimo);
        Task ActualizarStockMinimoAsync(Guid idProducto, int stockMinimo, Guid idUsuario);

        Task<AjusteResultado> AjustarAsync(AjusteManualCrear ajuste, bool esAdministrador, Guid idUsuario);
        Task<IEnumerable<SolicitudAjuste>> ListarSolicitudesAsync(string? estado);
        Task ResolverSolicitudAsync(Guid idSolicitud, bool aprobar, Guid idUsuario);

        Task<IEnumerable<AlertaInventario>> ListarAlertasAsync(string? estado, string? destino);
        Task ResolverAlertaAsync(Guid idAlerta, Guid idUsuario);
        Task<IEnumerable<MovimientoInventario>> ListarMovimientosAsync(Guid? idProducto, int top);
        Task<VerificacionResultado> VerificarAsync();

        Task<NotificacionStockCritico?> VerificarStockCriticoAsync();
        Task<IEnumerable<DestinatarioAlerta>> ListarDestinatariosAlertaAsync();
        Task MarcarNotificacionEnviadaAsync(Guid idNotificacion, bool enviado);
        Task<IEnumerable<NotificacionInventario>> ListarNotificacionesAsync(string? estado);
        Task MarcarNotificacionLeidaAsync(Guid idNotificacion, Guid idUsuario);

        Task<Guid> ProgramarConteoAsync(ConteoProgramar conteo, Guid idUsuario);
        Task<IEnumerable<ConteoProgramado>> ListarConteosAsync(string? estado);
        Task<IEnumerable<ProductoConteo>> ObtenerProductosConteoAsync(Guid? idConteoProgramado, Guid? idCategoria);
        Task<ConteoResultado> RegistrarConteoAsync(Guid? idConteoProgramado, string itemsJson, Guid idUsuario);
    }
}

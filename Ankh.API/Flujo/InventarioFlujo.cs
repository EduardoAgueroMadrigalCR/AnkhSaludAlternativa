using Abstracciones.DA;
using Abstracciones.Excepciones;
using Abstracciones.Flujo;
using Abstracciones.Modelos;
using Abstracciones.Servicios;
using System.Net;
using System.Text.Json;

namespace Flujo
{
    public class InventarioFlujo : IInventarioFlujo
    {
        private const int MaximoMovimientos = 200;
        private readonly IInventarioDA _inventarioDA;
        private readonly ICorreoServicio _correoServicio;

        public InventarioFlujo(IInventarioDA inventarioDA, ICorreoServicio correoServicio)
        {
            _inventarioDA = inventarioDA;
            _correoServicio = correoServicio;
        }

        public async Task<IEnumerable<ProductoInventario>> ListarAsync(bool soloBajoMinimo)
            => await _inventarioDA.ListarAsync(soloBajoMinimo);

        public async Task ActualizarStockMinimoAsync(Guid idProducto, int stockMinimo, Guid idUsuario)
            => await _inventarioDA.ActualizarStockMinimoAsync(idProducto, stockMinimo, idUsuario);

        public async Task<AjusteResultado> AjustarAsync(AjusteManualCrear ajuste, bool esAdministrador, Guid idUsuario)
        {
            if (ajuste.IdProducto == Guid.Empty)
                throw new ReglaNegocioException(400, "Seleccione el producto");
            ajuste.Motivo = ajuste.Motivo?.Trim();
            return await _inventarioDA.AjustarAsync(ajuste, esAdministrador, idUsuario);
        }

        public async Task<IEnumerable<SolicitudAjuste>> ListarSolicitudesAsync(string? estado)
            => await _inventarioDA.ListarSolicitudesAsync(string.IsNullOrWhiteSpace(estado) ? null : estado);

        public async Task ResolverSolicitudAsync(Guid idSolicitud, bool aprobar, Guid idUsuario)
            => await _inventarioDA.ResolverSolicitudAsync(idSolicitud, aprobar, idUsuario);

        // Alertas y movimientos
        public async Task<IEnumerable<AlertaInventario>> ListarAlertasAsync(string? estado, string? destino)
            => await _inventarioDA.ListarAlertasAsync(string.IsNullOrWhiteSpace(estado) ? null : estado, destino);

        public async Task ResolverAlertaAsync(Guid idAlerta, Guid idUsuario)
            => await _inventarioDA.ResolverAlertaAsync(idAlerta, idUsuario);

        public async Task<IEnumerable<MovimientoInventario>> ListarMovimientosAsync(Guid? idProducto)
            => await _inventarioDA.ListarMovimientosAsync(idProducto, MaximoMovimientos);

        public async Task<VerificacionResultado> VerificarAsync()
        {
            var resultado = await _inventarioDA.VerificarAsync();
            await NotificarStockCriticoAsync();
            return resultado;
        }

        public async Task NotificarStockCriticoAsync()
        {
            var notificacion = await _inventarioDA.VerificarStockCriticoAsync();
            if (notificacion == null) return;

            var destinatarios = (await _inventarioDA.ListarDestinatariosAlertaAsync()).ToList();
            var cuerpo = $"<h3>{WebUtility.HtmlEncode(notificacion.Asunto)}</h3>" +
                         $"<p>{WebUtility.HtmlEncode(notificacion.Mensaje)}</p>" +
                         "<p>Ingrese al sistema (Panel &rarr; Notificaciones) para revisar la alerta.</p>";

            var enviado = false;
            foreach (var destinatario in destinatarios)
            {
                if (await _correoServicio.EnviarAsync(destinatario.CorreoElectronico, notificacion.Asunto, cuerpo))
                    enviado = true;
            }
            await _inventarioDA.MarcarNotificacionEnviadaAsync(notificacion.Id, enviado);
        }

        public async Task<IEnumerable<NotificacionInventario>> ListarNotificacionesAsync(string? estado)
            => await _inventarioDA.ListarNotificacionesAsync(string.IsNullOrWhiteSpace(estado) ? null : estado);

        public async Task MarcarNotificacionLeidaAsync(Guid idNotificacion, Guid idUsuario)
            => await _inventarioDA.MarcarNotificacionLeidaAsync(idNotificacion, idUsuario);

        public async Task<Guid> ProgramarConteoAsync(ConteoProgramar conteo, Guid idUsuario)
        {
            conteo.Nombre = conteo.Nombre?.Trim() ?? string.Empty;
            return await _inventarioDA.ProgramarConteoAsync(conteo, idUsuario);
        }

        public async Task<IEnumerable<ConteoProgramado>> ListarConteosAsync(string? estado)
            => await _inventarioDA.ListarConteosAsync(string.IsNullOrWhiteSpace(estado) ? null : estado);

        public async Task<IEnumerable<ProductoConteo>> ObtenerProductosConteoAsync(Guid? idConteoProgramado, Guid? idCategoria)
            => await _inventarioDA.ObtenerProductosConteoAsync(idConteoProgramado, idCategoria);

        public async Task<ConteoResultado> RegistrarConteoAsync(ConteoRegistrar conteo, Guid idUsuario)
        {
            if (conteo.Items == null || conteo.Items.Count == 0)
                throw new ReglaNegocioException(400, "Ingrese la cantidad contada de al menos un producto");

            var itemsJson = JsonSerializer.Serialize(conteo.Items.Select(i => new { idProducto = i.IdProducto, cantidad = i.Cantidad }));
            return await _inventarioDA.RegistrarConteoAsync(conteo.IdConteoProgramado, itemsJson, idUsuario);
        }
    }
}

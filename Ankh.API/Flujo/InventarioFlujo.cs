using Abstracciones.DA;
using Abstracciones.Excepciones;
using Abstracciones.Flujo;
using Abstracciones.Modelos;
using System.Text.Json;

namespace Flujo
{
    public class InventarioFlujo : IInventarioFlujo
    {
        private const int MaximoMovimientos = 200;
        private readonly IInventarioDA _inventarioDA;

        public InventarioFlujo(IInventarioDA inventarioDA)
        {
            _inventarioDA = inventarioDA;
        }

        public async Task<IEnumerable<ProductoInventario>> ListarAsync(bool soloBajoMinimo)
            => await _inventarioDA.ListarAsync(soloBajoMinimo);

        // RF-18
        public async Task ActualizarStockMinimoAsync(Guid idProducto, int stockMinimo, Guid idUsuario)
            => await _inventarioDA.ActualizarStockMinimoAsync(idProducto, stockMinimo, idUsuario);

        // RF-16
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

        // RF-18 / RF-20: la llama el servicio de fondo y el botón "Verificar ahora"
        public async Task<VerificacionResultado> VerificarAsync() => await _inventarioDA.VerificarAsync();

        // RF-20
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

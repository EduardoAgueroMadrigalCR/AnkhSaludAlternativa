using Abstracciones.Flujo;

namespace API.Background
{
    /// <summary>
    /// RF-18 y RF-20: cada cierto tiempo revisa el inventario (stock bajo el mínimo) y habilita los conteos
    /// programados cuya fecha ya llegó. El intervalo se puede cambiar con "Inventario:MinutosVerificacion"
    /// en appsettings.json (por defecto, 5 minutos).
    /// </summary>
    public class VerificacionInventarioService : BackgroundService
    {
        private readonly IServiceScopeFactory _scopeFactory;
        private readonly ILogger<VerificacionInventarioService> _logger;
        private readonly TimeSpan _intervalo;

        public VerificacionInventarioService(IServiceScopeFactory scopeFactory, IConfiguration configuration,
                                             ILogger<VerificacionInventarioService> logger)
        {
            _scopeFactory = scopeFactory;
            _logger = logger;
            var minutos = configuration.GetValue<int?>("Inventario:MinutosVerificacion") ?? 5;
            _intervalo = TimeSpan.FromMinutes(Math.Max(1, minutos));
        }

        protected override async Task ExecuteAsync(CancellationToken stoppingToken)
        {
            try { await Task.Delay(TimeSpan.FromSeconds(15), stoppingToken); }
            catch (TaskCanceledException) { return; }

            while (!stoppingToken.IsCancellationRequested)
            {
                try
                {
                    using var scope = _scopeFactory.CreateScope();
                    var inventario = scope.ServiceProvider.GetRequiredService<IInventarioFlujo>();
                    var resultado = await inventario.VerificarAsync();
                    if (resultado.AlertasStockCreadas > 0 || resultado.ConteosHabilitados > 0)
                        _logger.LogInformation("Verificación de inventario: {Alertas} alertas de stock, {Conteos} conteos habilitados",
                            resultado.AlertasStockCreadas, resultado.ConteosHabilitados);
                }
                catch (Exception ex)
                {
                    _logger.LogError(ex, "No se pudo ejecutar la verificación periódica de inventario");
                }

                try { await Task.Delay(_intervalo, stoppingToken); }
                catch (TaskCanceledException) { break; }
            }
        }
    }
}

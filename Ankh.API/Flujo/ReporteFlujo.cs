using Abstracciones.DA;
using Abstracciones.Excepciones;
using Abstracciones.Flujo;
using Abstracciones.Modelos;
using ClosedXML.Excel;

namespace Flujo
{
    public class ReporteFlujo : IReporteFlujo
    {
        private const string MensajeRangoInvalido = "El rango de fechas no es válido";
        private readonly IReporteDA _reporteDA;

        public ReporteFlujo(IReporteDA reporteDA)
        {
            _reporteDA = reporteDA;
        }

        public async Task<DashboardVentas> ObtenerDashboardAsync(DateTime? desde, DateTime? hasta)
        {
            if (!desde.HasValue && !hasta.HasValue)
            {
                var hoy = DateTime.Today;
                desde = new DateTime(hoy.Year, 1, 1);
                hasta = hoy;
            }
            var (d, h) = ValidarRango(desde, hasta);
            return await _reporteDA.ObtenerDashboardAsync(d, h);
        }

        public async Task<IEnumerable<MovimientoInventario>> ReporteMovimientosAsync(DateTime? desde, DateTime? hasta)
        {
            var (d, h) = ValidarRango(desde, hasta);
            return await _reporteDA.ReporteMovimientosAsync(d, h);
        }

        public async Task<byte[]> GenerarExcelMovimientosAsync(DateTime? desde, DateTime? hasta)
        {
            var (d, h) = ValidarRango(desde, hasta);
            var movimientos = (await _reporteDA.ReporteMovimientosAsync(d, h)).ToList();

            using var libro = new XLWorkbook();
            var hoja = libro.Worksheets.Add("Movimientos");
            hoja.Cell(1, 1).Value = $"Movimientos de inventario del {d:dd/MM/yyyy} al {h:dd/MM/yyyy}";
            hoja.Cell(1, 1).Style.Font.Bold = true;

            var encabezados = new[] { "Fecha", "Código", "Producto", "Tipo", "Clasificación", "Cantidad", "Stock anterior", "Stock nuevo", "Motivo", "Factura", "Revertido", "Usuario" };
            for (var i = 0; i < encabezados.Length; i++)
            {
                var celda = hoja.Cell(3, i + 1);
                celda.Value = encabezados[i];
                celda.Style.Font.Bold = true;
                celda.Style.Fill.BackgroundColor = XLColor.LightGray;
            }

            var fila = 4;
            foreach (var m in movimientos)
            {
                hoja.Cell(fila, 1).Value = m.Fecha;
                hoja.Cell(fila, 1).Style.DateFormat.Format = "dd/MM/yyyy HH:mm";
                hoja.Cell(fila, 2).Value = m.CodigoProducto;
                hoja.Cell(fila, 3).Value = m.Producto;
                hoja.Cell(fila, 4).Value = m.Tipo;
                hoja.Cell(fila, 5).Value = m.Clasificacion;
                hoja.Cell(fila, 6).Value = m.Cantidad;
                hoja.Cell(fila, 7).Value = m.StockAnterior;
                hoja.Cell(fila, 8).Value = m.StockNuevo;
                hoja.Cell(fila, 9).Value = m.Motivo ?? string.Empty;
                hoja.Cell(fila, 10).Value = m.NumeroFactura ?? string.Empty;
                hoja.Cell(fila, 11).Value = m.Revertido ? "Sí" : "No";
                hoja.Cell(fila, 12).Value = m.Usuario ?? string.Empty;
                fila++;
            }

            hoja.Columns().AdjustToContents();
            using var memoria = new MemoryStream();
            libro.SaveAs(memoria);
            return memoria.ToArray();
        }

        private static (DateTime Desde, DateTime Hasta) ValidarRango(DateTime? desde, DateTime? hasta)
        {
            if (!desde.HasValue || !hasta.HasValue)
                throw new ReglaNegocioException(400, "Seleccione la fecha inicial y la fecha final");
            if (hasta.Value.Date < desde.Value.Date)
                throw new ReglaNegocioException(400, MensajeRangoInvalido);
            return (desde.Value.Date, hasta.Value.Date);
        }
    }
}

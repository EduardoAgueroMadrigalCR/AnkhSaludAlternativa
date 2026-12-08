namespace Abstracciones.Modelos
{
    public class ResumenVentas
    {
        public int CantidadVentas { get; set; }
        public decimal TotalVentas { get; set; }
        public decimal TicketPromedio { get; set; }
        public decimal TotalDescuentos { get; set; }
        public int UnidadesVendidas { get; set; }
    }

    public class ProductoVendido
    {
        public string CodigoProducto { get; set; } = string.Empty;
        public string Producto { get; set; } = string.Empty;
        public int Unidades { get; set; }
        public decimal Monto { get; set; }
    }

    public class VentaMensual
    {
        public int Anio { get; set; }
        public int Mes { get; set; }
        public int Cantidad { get; set; }
        public decimal Total { get; set; }
    }

    public class DashboardVentas
    {
        public DateTime Desde { get; set; }
        public DateTime Hasta { get; set; }
        public ResumenVentas Resumen { get; set; } = new();
        public List<ProductoVendido> ProductosTop { get; set; } = new();
        public List<VentaMensual> Mensual { get; set; } = new();
        public bool SinDatos { get; set; }
    }
}

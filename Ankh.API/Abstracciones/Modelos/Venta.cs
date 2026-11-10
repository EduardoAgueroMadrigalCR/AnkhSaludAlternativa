namespace Abstracciones.Modelos
{
    public class AnulacionRequest
    {
        public string? Motivo { get; set; }
    }

    // RF-17
    public class VentaItem
    {
        public Guid IdProducto { get; set; }
        public int Cantidad { get; set; }
    }

    public class VentaConfirmar
    {
        public List<VentaItem> Items { get; set; } = new();
        // La factura se emite junto con la venta (el home ya muestra "Factura de compra" al pagar)
        public bool EmitirFactura { get; set; } = true;
    }

    public class VentaResultado
    {
        public Guid Id { get; set; }
        public string Numero { get; set; } = string.Empty;
        public decimal Total { get; set; }
        public Guid? IdFactura { get; set; }
        public string? NumeroFactura { get; set; }
        public bool Inconsistencia { get; set; }
    }

    public class Venta
    {
        public Guid Id { get; set; }
        public string Numero { get; set; } = string.Empty;
        public DateTime Fecha { get; set; }
        public string? Cliente { get; set; }
        public decimal Total { get; set; }
        public string Estado { get; set; } = string.Empty;
        public Guid? IdFactura { get; set; }
        public string? NumeroFactura { get; set; }
        public string? EstadoFactura { get; set; }
    }

    public class VentaDetalleLinea
    {
        public string CodigoProducto { get; set; } = string.Empty;
        public string Producto { get; set; } = string.Empty;
        public int Cantidad { get; set; }
        public decimal PrecioUnitario { get; set; }
        public decimal Subtotal { get; set; }
    }

    // RF-19
    public class FacturaItem
    {
        public Guid IdProducto { get; set; }
        public int Cantidad { get; set; }
        public decimal? PrecioUnitario { get; set; }
    }

    public class FacturaEmitir
    {
        // Opcional: si no se envía, se factura exactamente lo vendido
        public List<FacturaItem>? Items { get; set; }
    }

    public class FacturaResultado
    {
        public Guid Id { get; set; }
        public string Numero { get; set; } = string.Empty;
        public decimal Total { get; set; }
        public bool Inconsistencia { get; set; }
    }
}

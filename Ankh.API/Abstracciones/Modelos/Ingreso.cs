namespace Abstracciones.Modelos
{
    // RF-14
    public class IngresoCrear
    {
        public Guid IdProveedor { get; set; }
        public Guid IdProducto { get; set; }
        public int Cantidad { get; set; }
        public decimal PrecioCompra { get; set; }
        // true cuando el administrador confirma la relación producto-proveedor (RF-14 escenario 3)
        public bool ConfirmarRelacion { get; set; }
    }

    public class IngresoResultado
    {
        public bool RequiereConfirmacion { get; set; }
        public string? Mensaje { get; set; }
        public Guid? IdIngreso { get; set; }
        public string? Numero { get; set; }
        public int? StockNuevo { get; set; }
    }

    // RF-15: comprobante de entrada / historial
    public class Ingreso
    {
        public Guid Id { get; set; }
        public string Numero { get; set; } = string.Empty;
        public DateTime Fecha { get; set; }
        public Guid IdProveedor { get; set; }
        public string Proveedor { get; set; } = string.Empty;
        public Guid IdProducto { get; set; }
        public string CodigoProducto { get; set; } = string.Empty;
        public string Producto { get; set; } = string.Empty;
        public int Cantidad { get; set; }
        public decimal PrecioCompra { get; set; }
        public decimal Total { get; set; }
        public string Estado { get; set; } = string.Empty;
        public string? Responsable { get; set; }
        public DateTime? FechaAnulacion { get; set; }
        public string? MotivoAnulacion { get; set; }
    }

    public class IngresoFiltro
    {
        public Guid? IdProducto { get; set; }
        public Guid? IdProveedor { get; set; }
        public DateTime? Desde { get; set; }
        public DateTime? Hasta { get; set; }
    }
}

namespace Abstracciones.Modelos
{
    public class ProductoInventario
    {
        public Guid Id { get; set; }
        public string CodigoProducto { get; set; } = string.Empty;
        public string Nombre { get; set; } = string.Empty;
        public string Marca { get; set; } = string.Empty;
        public string Categoria { get; set; } = string.Empty;
        public int Stock { get; set; }
        public int StockMinimo { get; set; }
        public bool Descontinuado { get; set; }
        public bool BajoMinimo { get; set; }
    }

    public class StockMinimoActualizar
    {
        public int StockMinimo { get; set; }
    }

    public class AjusteManualCrear
    {
        public Guid IdProducto { get; set; }
        public int Cantidad { get; set; }
        public string? Motivo { get; set; }
    }

    public class AjusteResultado
    {
        public bool Aplicado { get; set; }
        public bool RequiereAprobacion { get; set; }
        public int Limite { get; set; }
        public int? StockNuevo { get; set; }
    }

    public class SolicitudAjuste
    {
        public Guid Id { get; set; }
        public Guid IdProducto { get; set; }
        public string CodigoProducto { get; set; } = string.Empty;
        public string Producto { get; set; } = string.Empty;
        public int Cantidad { get; set; }
        public string Motivo { get; set; } = string.Empty;
        public string? Solicitante { get; set; }
        public DateTime FechaSolicitud { get; set; }
        public string Estado { get; set; } = string.Empty;
        public DateTime? FechaResolucion { get; set; }
    }

    public class ResolverSolicitudRequest
    {
        public bool Aprobar { get; set; }
    }

    public class AlertaInventario
    {
        public Guid Id { get; set; }
        public string Tipo { get; set; } = string.Empty;
        public string Destino { get; set; } = string.Empty;
        public Guid? IdProducto { get; set; }
        public string Mensaje { get; set; } = string.Empty;
        public string Estado { get; set; } = string.Empty;
        public DateTime FechaCreacion { get; set; }
    }

    public class MovimientoInventario
    {
        public long Id { get; set; }
        public DateTime Fecha { get; set; }
        public string CodigoProducto { get; set; } = string.Empty;
        public string Producto { get; set; } = string.Empty;
        public string Tipo { get; set; } = string.Empty;
        public string Clasificacion { get; set; } = string.Empty;
        public int Cantidad { get; set; }
        public int StockAnterior { get; set; }
        public int StockNuevo { get; set; }
        public string? Motivo { get; set; }
        public string? NumeroFactura { get; set; }
        public bool Revertido { get; set; }
        public string? Usuario { get; set; }
    }

    public class VerificacionResultado
    {
        public int AlertasStockCreadas { get; set; }
        public int ConteosHabilitados { get; set; }
    }

    public class ConteoProgramar
    {
        public string Nombre { get; set; } = string.Empty;
        public DateTime FechaProgramada { get; set; }
        public Guid? IdCategoria { get; set; }
    }

    public class ConteoProgramado
    {
        public Guid Id { get; set; }
        public string Nombre { get; set; } = string.Empty;
        public DateTime FechaProgramada { get; set; }
        public Guid? IdCategoria { get; set; }
        public string Categoria { get; set; } = string.Empty;
        public string Estado { get; set; } = string.Empty;
        public DateTime? FechaHabilitado { get; set; }
    }

    public class ProductoConteo
    {
        public Guid Id { get; set; }
        public string CodigoProducto { get; set; } = string.Empty;
        public string Nombre { get; set; } = string.Empty;
        public string Marca { get; set; } = string.Empty;
        public string Categoria { get; set; } = string.Empty;
    }

    public class ConteoItem
    {
        public Guid IdProducto { get; set; }
        public int Cantidad { get; set; }
    }

    public class ConteoRegistrar
    {
        public Guid? IdConteoProgramado { get; set; }
        public List<ConteoItem> Items { get; set; } = new();
    }

    public class ConteoResultado
    {
        public Guid Id { get; set; }
        public int TotalProductos { get; set; }
        public int Conformes { get; set; }
        public int Discrepancias { get; set; }
    }

    public class NotificacionStockCritico
    {
        public Guid Id { get; set; }
        public string Asunto { get; set; } = string.Empty;
        public string Mensaje { get; set; } = string.Empty;
        public int CantidadProductos { get; set; }
    }

    public class DestinatarioAlerta
    {
        public string Nombre { get; set; } = string.Empty;
        public string CorreoElectronico { get; set; } = string.Empty;
    }

    public class NotificacionInventario
    {
        public Guid Id { get; set; }
        public string Tipo { get; set; } = string.Empty;
        public string Asunto { get; set; } = string.Empty;
        public string Mensaje { get; set; } = string.Empty;
        public int CantidadProductos { get; set; }
        public bool? CorreoEnviado { get; set; }
        public DateTime FechaCreacion { get; set; }
        public bool Leida { get; set; }
        public DateTime? FechaLectura { get; set; }
        public string? UsuarioLee { get; set; }
    }
}

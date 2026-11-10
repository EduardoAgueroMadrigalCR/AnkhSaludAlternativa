using System.ComponentModel.DataAnnotations;

namespace Abstracciones.Modelos
{
    // RF-21
    public class ProveedorGuardar
    {
        [Required(ErrorMessage = "La razón social es obligatoria")]
        [StringLength(150, ErrorMessage = "La razón social no puede superar 150 caracteres")]
        public string RazonSocial { get; set; } = string.Empty;

        [Required(ErrorMessage = "La identificación tributaria es obligatoria")]
        [StringLength(30, ErrorMessage = "La identificación tributaria no puede superar 30 caracteres")]
        public string IdentificacionTributaria { get; set; } = string.Empty;

        [StringLength(100, ErrorMessage = "El nombre de contacto no puede superar 100 caracteres")]
        public string? ContactoNombre { get; set; }

        [Required(ErrorMessage = "El teléfono es obligatorio")]
        [StringLength(30, ErrorMessage = "El teléfono no puede superar 30 caracteres")]
        public string Telefono { get; set; } = string.Empty;

        [Required(ErrorMessage = "El correo es obligatorio")]
        [EmailAddress(ErrorMessage = "El formato del correo no es válido")]
        [StringLength(150, ErrorMessage = "El correo no puede superar 150 caracteres")]
        public string Correo { get; set; } = string.Empty;

        [StringLength(250, ErrorMessage = "La dirección no puede superar 250 caracteres")]
        public string? Direccion { get; set; }

        [StringLength(100, ErrorMessage = "La ubicación no puede superar 100 caracteres")]
        public string? Ubicacion { get; set; }

        // Marcas que suministra. En una edición, null significa "no cambiar las marcas"
        public List<Guid>? Marcas { get; set; }
    }

    // Fila del listado (RF-22)
    public class Proveedor
    {
        public Guid Id { get; set; }
        public string RazonSocial { get; set; } = string.Empty;
        public string IdentificacionTributaria { get; set; } = string.Empty;
        public string? ContactoNombre { get; set; }
        public string Telefono { get; set; } = string.Empty;
        public string Correo { get; set; } = string.Empty;
        public string? Direccion { get; set; }
        public string? Ubicacion { get; set; }
        public string? Marcas { get; set; }
        public int Compras { get; set; }
    }

    public class ProveedorDetalle
    {
        public Guid Id { get; set; }
        public string RazonSocial { get; set; } = string.Empty;
        public string IdentificacionTributaria { get; set; } = string.Empty;
        public string? ContactoNombre { get; set; }
        public string Telefono { get; set; } = string.Empty;
        public string Correo { get; set; } = string.Empty;
        public string? Direccion { get; set; }
        public string? Ubicacion { get; set; }
        public List<Marca> Marcas { get; set; } = new();
    }

    public class ProveedorFiltro
    {
        public string? Texto { get; set; }
        public Guid? IdMarca { get; set; }
        public string? Ubicacion { get; set; }
    }

    // RF-23: una "orden" es cada ingreso de mercadería registrado al proveedor
    public class ProveedorOrden
    {
        public Guid Id { get; set; }
        public string Numero { get; set; } = string.Empty;
        public DateTime Fecha { get; set; }
        public string CodigoProducto { get; set; } = string.Empty;
        public string Producto { get; set; } = string.Empty;
        public int Cantidad { get; set; }
        public decimal PrecioCompra { get; set; }
        public decimal Monto { get; set; }
        public string Estado { get; set; } = string.Empty;
    }
}

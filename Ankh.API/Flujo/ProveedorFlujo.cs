using Abstracciones.DA;
using Abstracciones.Excepciones;
using Abstracciones.Flujo;
using Abstracciones.Modelos;

namespace Flujo
{
    public class ProveedorFlujo : IProveedorFlujo
    {
        private readonly IProveedorDA _proveedorDA;

        public ProveedorFlujo(IProveedorDA proveedorDA)
        {
            _proveedorDA = proveedorDA;
        }

        private static ProveedorGuardar Normalizar(ProveedorGuardar p)
        {
            p.RazonSocial = p.RazonSocial.Trim();
            p.IdentificacionTributaria = p.IdentificacionTributaria.Trim();
            p.ContactoNombre = string.IsNullOrWhiteSpace(p.ContactoNombre) ? null : p.ContactoNombre.Trim();
            p.Telefono = p.Telefono.Trim();
            p.Correo = p.Correo.Trim();
            p.Direccion = string.IsNullOrWhiteSpace(p.Direccion) ? null : p.Direccion.Trim();
            p.Ubicacion = string.IsNullOrWhiteSpace(p.Ubicacion) ? null : p.Ubicacion.Trim();
            return p;
        }

        // RF-21
        public async Task<Guid> CrearAsync(ProveedorGuardar proveedor, Guid idUsuario)
            => await _proveedorDA.CrearAsync(Normalizar(proveedor), idUsuario);

        public async Task ActualizarAsync(Guid id, ProveedorGuardar proveedor, Guid idUsuario)
            => await _proveedorDA.ActualizarAsync(id, Normalizar(proveedor), idUsuario);

        public async Task<ProveedorDetalle> ObtenerPorIdAsync(Guid id)
            => await _proveedorDA.ObtenerPorIdAsync(id) ?? throw new ReglaNegocioException(404, "El proveedor no existe");

        // RF-22
        public async Task<IEnumerable<Proveedor>> BuscarAsync(ProveedorFiltro filtro)
        {
            filtro.Texto = string.IsNullOrWhiteSpace(filtro.Texto) ? null : filtro.Texto.Trim();
            filtro.Ubicacion = string.IsNullOrWhiteSpace(filtro.Ubicacion) ? null : filtro.Ubicacion.Trim();
            return await _proveedorDA.BuscarAsync(filtro);
        }

        // RF-23
        public async Task<IEnumerable<ProveedorOrden>> ObtenerHistorialAsync(Guid idProveedor, DateTime? desde, DateTime? hasta)
        {
            if (desde.HasValue && hasta.HasValue && desde.Value.Date > hasta.Value.Date)
                throw new ReglaNegocioException(400, "La fecha inicial no puede ser posterior a la fecha final");
            return await _proveedorDA.ObtenerHistorialAsync(idProveedor, desde, hasta);
        }
    }
}

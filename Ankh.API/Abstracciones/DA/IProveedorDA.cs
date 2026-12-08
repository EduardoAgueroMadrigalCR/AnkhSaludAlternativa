using Abstracciones.Modelos;

namespace Abstracciones.DA
{
    public interface IProveedorDA
    {
        Task<Guid> CrearAsync(ProveedorGuardar proveedor, Guid idUsuario);
        Task ActualizarAsync(Guid id, ProveedorGuardar proveedor, Guid idUsuario);
        Task<ProveedorDetalle?> ObtenerPorIdAsync(Guid id);
        Task<IEnumerable<Proveedor>> BuscarAsync(ProveedorFiltro filtro);
        Task<IEnumerable<ProveedorOrden>> ObtenerHistorialAsync(Guid idProveedor, DateTime? desde, DateTime? hasta);
    }
}

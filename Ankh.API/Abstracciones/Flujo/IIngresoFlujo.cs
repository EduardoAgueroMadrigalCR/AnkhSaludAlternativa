using Abstracciones.Modelos;

namespace Abstracciones.Flujo
{
    public interface IIngresoFlujo
    {
        Task<IngresoResultado> RegistrarAsync(IngresoCrear ingreso, Guid idUsuario);
        Task AnularAsync(Guid idIngreso, string? motivo, Guid idUsuario);
        Task<IEnumerable<Ingreso>> ListarAsync(IngresoFiltro filtro);
        Task<Ingreso> ObtenerPorIdAsync(Guid id);
    }
}

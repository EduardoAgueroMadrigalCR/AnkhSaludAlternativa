using Abstracciones.DA;
using Abstracciones.Excepciones;
using Abstracciones.Flujo;
using Abstracciones.Modelos;

namespace Flujo
{
    public class IngresoFlujo : IIngresoFlujo
    {
        private readonly IIngresoDA _ingresoDA;

        public IngresoFlujo(IIngresoDA ingresoDA)
        {
            _ingresoDA = ingresoDA;
        }

        // RF-14
        public async Task<IngresoResultado> RegistrarAsync(IngresoCrear ingreso, Guid idUsuario)
        {
            if (ingreso.IdProveedor == Guid.Empty)
                throw new ReglaNegocioException(400, "Seleccione el proveedor");
            if (ingreso.IdProducto == Guid.Empty)
                throw new ReglaNegocioException(400, "Seleccione el producto");

            return await _ingresoDA.RegistrarAsync(ingreso, idUsuario);
        }

        // RF-15
        public async Task AnularAsync(Guid idIngreso, string? motivo, Guid idUsuario)
            => await _ingresoDA.AnularAsync(idIngreso, motivo?.Trim(), idUsuario);

        public async Task<IEnumerable<Ingreso>> ListarAsync(IngresoFiltro filtro)
        {
            if (filtro.Desde.HasValue && filtro.Hasta.HasValue && filtro.Desde.Value.Date > filtro.Hasta.Value.Date)
                throw new ReglaNegocioException(400, "La fecha inicial no puede ser posterior a la fecha final");
            return await _ingresoDA.ListarAsync(filtro);
        }

        public async Task<Ingreso> ObtenerPorIdAsync(Guid id)
            => await _ingresoDA.ObtenerPorIdAsync(id) ?? throw new ReglaNegocioException(404, "El comprobante no existe");
    }
}

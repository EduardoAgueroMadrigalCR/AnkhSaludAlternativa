using Abstracciones.Modelos;

namespace Abstracciones.Flujo
{
    public interface IUsuarioFlujo
    {
        Task<ResultadoCrearUsuario> CrearAsync(UsuarioCrear usuario, Guid idAdmin);
        Task<IEnumerable<Usuario>> ListarAsync();
        Task<IEnumerable<Rol>> ListarRolesAsync();
        Task CambiarRolAsync(Guid idUsuario, int idRol, Guid idAdmin);
        Task DesactivarAsync(Guid idUsuario, Guid idAdmin);
        Task ReactivarAsync(Guid idUsuario, Guid idAdmin);

        Task<bool> TieneAccesoAsync(Guid idUsuario, string modulo);
        Task<IEnumerable<string>> ObtenerModulosAsync(Guid idUsuario);

        Task<Usuario> ObtenerPerfilAsync(Guid idUsuario);
        Task ActualizarPerfilAsync(Guid idUsuario, PerfilActualizar perfil);
        Task CambiarPasswordAsync(Guid idUsuario, Guid idSesion, CambioPasswordRequest solicitud);
    }
}

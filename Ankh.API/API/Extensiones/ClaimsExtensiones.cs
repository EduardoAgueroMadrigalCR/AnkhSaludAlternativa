using System.Security.Claims;

namespace API.Extensiones
{
    public static class ClaimsExtensiones
    {
        public static Guid ObtenerIdUsuario(this ClaimsPrincipal usuario)
            => Guid.Parse(usuario.FindFirst("sub")?.Value ?? throw new UnauthorizedAccessException());

        public static Guid ObtenerIdSesion(this ClaimsPrincipal usuario)
            => Guid.Parse(usuario.FindFirst("sid")?.Value ?? throw new UnauthorizedAccessException());

        // Para endpoints públicos (por ejemplo el pago del home): hay usuario solo si inició sesión
        public static Guid? ObtenerIdUsuarioOpcional(this ClaimsPrincipal usuario)
            => Guid.TryParse(usuario.FindFirst("sub")?.Value, out var id) ? id : null;

        public static string? ObtenerNombre(this ClaimsPrincipal usuario)
            => usuario.FindFirst("name")?.Value;
    }
}

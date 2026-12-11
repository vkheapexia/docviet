using System.Security.Claims;
using DocViet.Application.Abstractions;

namespace DocViet.Api.Services;

internal sealed class HttpCurrentUser : ICurrentUser
{
    private static readonly IReadOnlySet<string> _emptyRoles = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
    private readonly IHttpContextAccessor _httpContextAccessor;

    public HttpCurrentUser(IHttpContextAccessor httpContextAccessor)
    {
        ArgumentNullException.ThrowIfNull(httpContextAccessor);
        _httpContextAccessor = httpContextAccessor;
    }

    public Guid? UserId
    {
        get
        {
            ClaimsPrincipal? user = _httpContextAccessor.HttpContext?.User;
            string? rawId = user?.FindFirstValue(ClaimTypes.NameIdentifier)
                ?? user?.FindFirstValue("sub");

            return Guid.TryParse(rawId, out Guid userId) ? userId : null;
        }
    }

    public bool IsAuthenticated =>
        _httpContextAccessor.HttpContext?.User?.Identity?.IsAuthenticated == true && UserId.HasValue;

    public IReadOnlySet<string> Roles
    {
        get
        {
            ClaimsPrincipal? user = _httpContextAccessor.HttpContext?.User;
            if (user is null)
            {
                return _emptyRoles;
            }

            var roles = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            foreach (Claim claim in user.FindAll(ClaimTypes.Role))
            {
                roles.Add(claim.Value);
            }

            foreach (Claim claim in user.FindAll("role"))
            {
                roles.Add(claim.Value);
            }

            return roles;
        }
    }

    public bool IsInRole(string role)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(role);
        return Roles.Contains(role);
    }
}


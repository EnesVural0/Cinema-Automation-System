using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;

namespace ErzurumSinemaOtomasyon.Filters
{
    public class RoleAuthorizeAttribute : ActionFilterAttribute
    {
        private readonly int[] _roles;

        public RoleAuthorizeAttribute(params int[] roles)
        {
            _roles = roles;
        }

        public override void OnActionExecuting(ActionExecutingContext context)
        {
            var session = context.HttpContext.Session;

            var roleId = session.GetInt32("RoleId");

            // Login değilse
            if (!roleId.HasValue)
            {
                context.Result = new RedirectToActionResult("Login", "Auth", null);
                return;
            }

            // Rol yetkisi yoksa
            if (!_roles.Contains(roleId.Value))
            {
                context.Result = new StatusCodeResult(403); // Forbidden
                return;
            }

            base.OnActionExecuting(context);
        }
    }
}

using Microsoft.AspNetCore.Mvc;
using ErzurumSinemaOtomasyon.Filters;

namespace ErzurumSinemaOtomasyon.Controllers
{
    [RoleAuthorize(1)] // SADECE ADMIN
    public class AdminHomeController : Controller
    {
        public IActionResult Index()
        {
            return Content("ADMIN PANEL - OK");
        }
    }
}

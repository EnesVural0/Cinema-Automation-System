using Microsoft.AspNetCore.Mvc;
using ErzurumSinemaOtomasyon.Filters;

namespace ErzurumSinemaOtomasyon.Controllers
{
    [RoleAuthorize(1, 3)] // Admin + Firma Sahibi
    public class OwnerHomeController : Controller
    {
        public IActionResult Index()
        {
            var cinemaId = HttpContext.Session.GetInt32("CinemaId");

            if (!cinemaId.HasValue)
                return BadRequest("Sinema bilgisi bulunamadı.");

            ViewBag.CinemaId = cinemaId.Value;
            return View();
        }
    }
}

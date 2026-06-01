using Microsoft.AspNetCore.Mvc;
using ErzurumSinemaOtomasyon.Data;
using ErzurumSinemaOtomasyon.Models;

namespace ErzurumSinemaOtomasyon.Controllers
{
    public class HomeController : Controller
    {
        private readonly MovieSessionRepository _repo;

        public HomeController(MovieSessionRepository repo)
        {
            _repo = repo;
        }

        public IActionResult Index()
        {
            var roleId = HttpContext.Session.GetInt32("RoleId");

            // Login deðilse veya yetkisizse
            if (!roleId.HasValue || (roleId != 1 && roleId != 2))
                return RedirectToAction("Login", "Auth");

            var list = _repo.GetAll();
            return View(list);
        }
    }
}

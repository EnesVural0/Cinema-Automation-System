using Microsoft.AspNetCore.Mvc;
using ErzurumSinemaOtomasyon.Data;
using Microsoft.AspNetCore.Http;

namespace ErzurumSinemaOtomasyon.Controllers
{
    public class AuthController : Controller
    {
        private readonly AuthRepository _repo;

        public AuthController(AuthRepository repo)
        {
            _repo = repo;
        }

        // ---------- LOGIN ----------

        [HttpGet]
        public IActionResult Login()
        {
            return View();
        }

        [HttpPost]
        public IActionResult Login(string email, string password)
        {
            var user = _repo.Login(email, password);

            if (user == null)
            {
                ViewBag.Error = "Email veya şifre hatalı.";
                return View();
            }

            // EXTENSION METHOD'U STATİK ÇAĞIR
            SessionExtensions.SetInt32(HttpContext.Session, "UserId", user.UserId);
            SessionExtensions.SetInt32(HttpContext.Session, "RoleId", user.RoleId);

            if (user.CinemaId != null)
            {
                SessionExtensions.SetInt32(
    HttpContext.Session,
    "CinemaId",
    user.CinemaId
);

            }
            else
            {
                HttpContext.Session.Remove("CinemaId");
            }

            if (user.RoleId == 1)
                return RedirectToAction("Index", "AdminHome");

            if (user.RoleId == 3)
                return RedirectToAction("Index", "OwnerHome");

            return RedirectToAction("Index", "Home");

        }

        // ---------- REGISTER ----------

        [HttpGet]
        public IActionResult Register()
        {
            return View();
        }

        [HttpPost]
        public IActionResult Register(string fullName, string email, string password)
        {
            try
            {
                _repo.RegisterUser(fullName, email, password);
                return RedirectToAction("Login");
            }
            catch (Exception ex)
            {
                ViewBag.Error = ex.Message;
                return View();
            }
        }

        // ---------- LOGOUT ----------

        [HttpPost]
        public IActionResult Logout()
        {
            HttpContext.Session.Clear();
            return RedirectToAction("Login");
        }
    }
}

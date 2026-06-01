using Microsoft.AspNetCore.Mvc;
using ErzurumSinemaOtomasyon.Data;
using ErzurumSinemaOtomasyon.Filters;

namespace ErzurumSinemaOtomasyon.Controllers
{
    [RoleAuthorize(1, 3)] // Admin + Firma Sahibi
    public class OwnerHallController : Controller
    {
        private readonly OwnerHallRepository _repo;

        public OwnerHallController(OwnerHallRepository repo)
        {
            _repo = repo;
        }

        [HttpGet]
        public IActionResult Add()
        {
            return View();
        }

        [HttpPost]
        public IActionResult Add(string hallName, int seatCount)
        {
            var cinemaId = HttpContext.Session.GetInt32("CinemaId");
            if (!cinemaId.HasValue)
                return BadRequest("Sinema bulunamadı.");

            _repo.AddHall(cinemaId.Value, hallName, seatCount);
            return RedirectToAction("Index", "OwnerHome");
        }
    }
}

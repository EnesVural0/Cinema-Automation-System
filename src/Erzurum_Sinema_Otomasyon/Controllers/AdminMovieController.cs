using Microsoft.AspNetCore.Mvc;
using ErzurumSinemaOtomasyon.Data;
using ErzurumSinemaOtomasyon.Filters;

namespace ErzurumSinemaOtomasyon.Controllers
{
    [RoleAuthorize(1)] // SADECE ADMIN
    public class AdminMovieController : Controller
    {
        private readonly AdminMovieRepository _repo;

        public AdminMovieController(AdminMovieRepository repo)
        {
            _repo = repo;
        }

        public IActionResult Index()
        {
            var movies = _repo.GetMovies();
            return View(movies);
        }

        [HttpGet]
        public IActionResult Add()
        {
            return View();
        }

        [HttpPost]
        public IActionResult Add(string movieName, int duration, string description)
        {
            _repo.AddMovie(movieName, duration, description);
            return RedirectToAction("Index");
        }

        public IActionResult Delete(int id)
        {
            _repo.DeleteMovie(id);
            return RedirectToAction("Index");
        }
    }
}

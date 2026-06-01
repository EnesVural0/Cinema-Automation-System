using Microsoft.AspNetCore.Mvc;
using ErzurumSinemaOtomasyon.Data;
using ErzurumSinemaOtomasyon.Filters;
using Microsoft.Data.SqlClient;

namespace ErzurumSinemaOtomasyon.Controllers
{
    [RoleAuthorize(1, 3)] // Admin + Firma Sahibi
    public class OwnerSessionController : Controller
    {
        private readonly OwnerSessionRepository _repo;
        private readonly DbHelper _db;

        public OwnerSessionController(
            OwnerSessionRepository repo,
            DbHelper db)
        {
            _repo = repo;
            _db = db;
        }

        [HttpGet]
        public IActionResult Add()
        {
            var cinemaId = HttpContext.Session.GetInt32("CinemaId");
            if (!cinemaId.HasValue)
                return Unauthorized();

            ViewBag.Movies = GetMovies();
            ViewBag.Halls = GetHallsByCinema(cinemaId.Value);

            return View();
        }

        [HttpPost]
        public IActionResult Add(
            int movieId,
            int hallId,
            DateTime sessionDate,
            TimeSpan sessionTime,
            decimal priceStudent,
            decimal priceFull)
        {
            _repo.AddSession(movieId, hallId, sessionDate, sessionTime, priceStudent, priceFull);
            return RedirectToAction("Index", "OwnerHome");
        }

        // ================== YARDIMCI METOTLAR ==================

        private List<dynamic> GetMovies()
        {
            var list = new List<dynamic>();

            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand(
                "SELECT MovieId, MovieName FROM Movies WHERE IsActive = 1",
                con
            );

            con.Open();
            using var rdr = cmd.ExecuteReader();
            while (rdr.Read())
            {
                list.Add(new
                {
                    MovieId = (int)rdr["MovieId"],
                    MovieName = rdr["MovieName"].ToString()
                });
            }

            return list;
        }

        private List<dynamic> GetHallsByCinema(int cinemaId)
        {
            var list = new List<dynamic>();

            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand(
                "SELECT HallId, HallName FROM Halls WHERE CinemaId = @CinemaId",
                con
            );
            cmd.Parameters.AddWithValue("@CinemaId", cinemaId);

            con.Open();
            using var rdr = cmd.ExecuteReader();
            while (rdr.Read())
            {
                list.Add(new
                {
                    HallId = (int)rdr["HallId"],
                    HallName = rdr["HallName"].ToString()
                });
            }

            return list;
        }
    }
}

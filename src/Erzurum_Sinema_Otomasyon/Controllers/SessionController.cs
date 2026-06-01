using Microsoft.AspNetCore.Mvc;
using ErzurumSinemaOtomasyon.Data;
using ErzurumSinemaOtomasyon.Models;

namespace ErzurumSinemaOtomasyon.Controllers
{
    public class SessionController : Controller
    {
        private readonly MovieSessionRepository _sessionRepo;
        private readonly SeatRepository _seatRepo;

        public SessionController(
            MovieSessionRepository sessionRepo,
            SeatRepository seatRepo)
        {
            _sessionRepo = sessionRepo;
            _seatRepo = seatRepo;
        }

        [HttpGet]
        public IActionResult Seats(int sessionId)
        {
            if (sessionId <= 0)
                return BadRequest("Geçersiz seans.");

            // Seansı bul (HallId lazım)
            var session = _sessionRepo.GetAll()
                                      .FirstOrDefault(x => x.SessionId == sessionId);

            if (session == null)
                return NotFound("Seans bulunamadı.");

            // Tüm koltuklar
            var seats = _seatRepo.GetSeatsByHall(session.HallId);

            // Satılmış koltuklar
            var occupiedIds = _seatRepo.GetOccupiedSeatIds(sessionId);

            // Dolu / boş işaretle
            foreach (var seat in seats)
            {
                if (occupiedIds.Contains(seat.SeatId))
                    seat.IsOccupied = true;
            }

            ViewBag.SessionId = sessionId;
            return View(seats);
        }
    }
}

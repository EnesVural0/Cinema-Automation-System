using Microsoft.AspNetCore.Mvc;
using ErzurumSinemaOtomasyon.Data;

namespace ErzurumSinemaOtomasyon.Controllers
{
    public class TicketController : Controller
    {
        private readonly TicketRepository _ticketRepo;

        public TicketController(TicketRepository ticketRepo)
        {
            _ticketRepo = ticketRepo;
        }

        [HttpGet]
        public IActionResult Buy(int sessionId, int seatId, string returnUrl)
        {
            ViewBag.SessionId = sessionId;
            ViewBag.SeatId = seatId;
            ViewBag.ReturnUrl = returnUrl;
            return View();
        }

        [HttpPost]
        public IActionResult Buy(
            int sessionId,
            int seatId,
            string ticketType,
            string returnUrl)
        {
            var userId = HttpContext.Session.GetInt32("UserId");
            if (!userId.HasValue)
                return RedirectToAction("Login", "Auth");

            try
            {
                _ticketRepo.SellTicket(sessionId, seatId, userId.Value, ticketType);
                return Redirect(returnUrl);
            }
            catch (Exception ex)
            {
                ViewBag.Error = ex.Message;
                ViewBag.SessionId = sessionId;
                ViewBag.SeatId = seatId;
                ViewBag.ReturnUrl = returnUrl;
                return View();
            }
        }
    }
}

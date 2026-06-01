using Microsoft.AspNetCore.Mvc;
using ErzurumSinemaOtomasyon.Data;
using ErzurumSinemaOtomasyon.Filters;

namespace ErzurumSinemaOtomasyon.Controllers
{
    [RoleAuthorize(1, 2, 3)]
    public class BuffetController : Controller



    {
        private readonly BuffetRepository _repo;

        public BuffetController(BuffetRepository repo)
        {
            _repo = repo;
        }

        [HttpGet]
        [HttpGet]
        public IActionResult Index()
        {
            int cinemaId;

            var roleId = HttpContext.Session.GetInt32("RoleId");

            if (roleId == 3) // Firma Sahibi
            {
                var sessionCinemaId = HttpContext.Session.GetInt32("CinemaId");
                if (!sessionCinemaId.HasValue)
                    return BadRequest("Firma sahibine ait sinema bulunamadı.");

                cinemaId = sessionCinemaId.Value;
            }
            else
            {
                // Admin veya Kullanıcı → sistemdeki ilk aktif sinema
                cinemaId = _repo.GetFirstActiveCinemaId();
            }

            var products = _repo.GetProducts(cinemaId);
            return View(products);
        }


        [HttpPost]
        [RoleAuthorize(2)] // SADECE KULLANICI
        public IActionResult Buy(Dictionary<int, int> quantities)
        {
            var userId = HttpContext.Session.GetInt32("UserId");
            if (!userId.HasValue)
                return Unauthorized();

            int cinemaId;

            var roleId = HttpContext.Session.GetInt32("RoleId");

            if (roleId == 3) // Firma sahibi (zaten buraya giremez ama garanti)
            {
                return StatusCode(403);
            }
            else
            {
                // Kullanıcı → aktif sinema
                cinemaId = _repo.GetFirstActiveCinemaId();
            }

            var saleId = _repo.CreateSale(userId.Value, cinemaId);

            var products = _repo.GetProducts(cinemaId);

            foreach (var item in quantities)
            {
                if (item.Value <= 0) continue;

                var product = products.First(p => p.ProductId == item.Key);

                _repo.AddSaleDetail(
                    saleId,
                    product.ProductId,
                    item.Value,
                    product.Price
                );
            }

            _repo.UpdateTotalPrice(saleId);

            return RedirectToAction("Success");
        }


        public IActionResult Success()
        {
            return View();
        }
    }
}

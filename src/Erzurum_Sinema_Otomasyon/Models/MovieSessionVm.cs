namespace ErzurumSinemaOtomasyon.Models
{
    public class MovieSessionVm
    {
        public int SessionId { get; set; }
        public int HallId { get; set; }

        public string CinemaName { get; set; } = "";
        public string HallName { get; set; } = "";
        public string MovieName { get; set; } = "";
        public DateTime SessionDate { get; set; }
        public TimeSpan SessionTime { get; set; }
        public decimal PriceStudent { get; set; }
        public decimal PriceFull { get; set; }
    }
}

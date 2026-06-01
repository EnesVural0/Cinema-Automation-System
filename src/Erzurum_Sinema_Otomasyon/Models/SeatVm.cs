namespace ErzurumSinemaOtomasyon.Models
{
    public class SeatVm
    {
        public int SeatId { get; set; }
        public string SeatNumber { get; set; } = "";
        public bool IsOccupied { get; set; } // dolu mu?
    }
}

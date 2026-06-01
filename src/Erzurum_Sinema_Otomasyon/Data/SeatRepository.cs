using Microsoft.Data.SqlClient;
using ErzurumSinemaOtomasyon.Models;

namespace ErzurumSinemaOtomasyon.Data
{
    public class SeatRepository
    {
        private readonly DbHelper _db;

        public SeatRepository(DbHelper db)
        {
            _db = db;
        }

        // 1️⃣ Seansın salonundaki TÜM koltuklar
        public List<SeatVm> GetSeatsByHall(int hallId)
        {
            var list = new List<SeatVm>();

            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand(
                "SELECT SeatId, SeatNumber FROM Seats WHERE HallId=@HallId",
                con
            );
            cmd.Parameters.AddWithValue("@HallId", hallId);

            con.Open();
            using var rdr = cmd.ExecuteReader();

            while (rdr.Read())
            {
                list.Add(new SeatVm
                {
                    SeatId = (int)rdr["SeatId"],
                    SeatNumber = rdr["SeatNumber"].ToString()!,
                    IsOccupied = false
                });
            }

            return list;
        }

        // 2️⃣ Seans için SATILMIŞ koltuklar
        public List<int> GetOccupiedSeatIds(int sessionId)
        {
            var list = new List<int>();

            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand(
                "SELECT SeatId FROM Tickets WHERE SessionId=@SessionId",
                con
            );
            cmd.Parameters.AddWithValue("@SessionId", sessionId);

            con.Open();
            using var rdr = cmd.ExecuteReader();

            while (rdr.Read())
            {
                list.Add((int)rdr["SeatId"]);
            }

            return list;
        }
    }
}

using Microsoft.Data.SqlClient;

namespace ErzurumSinemaOtomasyon.Data
{
    public class OwnerHallRepository
    {
        private readonly DbHelper _db;

        public OwnerHallRepository(DbHelper db)
        {
            _db = db;
        }

        public void AddHall(int cinemaId, string hallName, int seatCount)
        {
            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand("sp_HallAdd", con);
            cmd.CommandType = System.Data.CommandType.StoredProcedure;

            cmd.Parameters.AddWithValue("@CinemaId", cinemaId);
            cmd.Parameters.AddWithValue("@HallName", hallName);
            cmd.Parameters.AddWithValue("@SeatCount", seatCount);

            con.Open();
            cmd.ExecuteNonQuery();
        }

        public List<dynamic> GetHallsByCinema(int cinemaId)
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

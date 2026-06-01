using Microsoft.Data.SqlClient;
using ErzurumSinemaOtomasyon.Models;

namespace ErzurumSinemaOtomasyon.Data
{
    public class MovieSessionRepository
    {
        private readonly DbHelper _db;

        public MovieSessionRepository(DbHelper db)
        {
            _db = db;
        }

        public List<MovieSessionVm> GetAll()
        {
            var list = new List<MovieSessionVm>();

            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand("SELECT * FROM vw_MovieSessions", con);

            con.Open();
            using var rdr = cmd.ExecuteReader();

            while (rdr.Read())
            {
                list.Add(new MovieSessionVm
                {
                    SessionId = (int)rdr["SessionId"],
                    HallId = (int)rdr["HallId"],

                    CinemaName = rdr["CinemaName"].ToString()!,
                    HallName = rdr["HallName"].ToString()!,
                    MovieName = rdr["MovieName"].ToString()!,
                    SessionDate = (DateTime)rdr["SessionDate"],
                    SessionTime = (TimeSpan)rdr["SessionTime"],
                    PriceStudent = (decimal)rdr["PriceStudent"],
                    PriceFull = (decimal)rdr["PriceFull"]
                });
            }

            return list;
        }
    }
}

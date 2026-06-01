using Microsoft.Data.SqlClient;

namespace ErzurumSinemaOtomasyon.Data
{
    public class OwnerSessionRepository
    {
        private readonly DbHelper _db;

        public OwnerSessionRepository(DbHelper db)
        {
            _db = db;
        }

        public void AddSession(
            int movieId,
            int hallId,
            DateTime sessionDate,
            TimeSpan sessionTime,
            decimal priceStudent,
            decimal priceFull)
        {
            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand("sp_SessionAdd", con);
            cmd.CommandType = System.Data.CommandType.StoredProcedure;

            cmd.Parameters.AddWithValue("@MovieId", movieId);
            cmd.Parameters.AddWithValue("@HallId", hallId);
            cmd.Parameters.AddWithValue("@SessionDate", sessionDate.Date);
            cmd.Parameters.AddWithValue("@SessionTime", sessionTime);
            cmd.Parameters.AddWithValue("@PriceStudent", priceStudent);
            cmd.Parameters.AddWithValue("@PriceFull", priceFull);

            con.Open();
            cmd.ExecuteNonQuery();
        }
    }
}

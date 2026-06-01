using Microsoft.Data.SqlClient;

namespace ErzurumSinemaOtomasyon.Data
{
    public class TicketRepository
    {
        private readonly DbHelper _db;

        public TicketRepository(DbHelper db)
        {
            _db = db;
        }

        public void SellTicket(int sessionId, int seatId, int userId, string ticketType)
        {
            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand("sp_TicketSell", con);
            cmd.CommandType = System.Data.CommandType.StoredProcedure;

            cmd.Parameters.AddWithValue("@SessionId", sessionId);
            cmd.Parameters.AddWithValue("@SeatId", seatId);
            cmd.Parameters.AddWithValue("@UserId", userId);
            cmd.Parameters.AddWithValue("@TicketType", ticketType);

            con.Open();
            cmd.ExecuteNonQuery();
        }
    }
}

using Microsoft.Data.SqlClient;

namespace ErzurumSinemaOtomasyon.Data
{
    public class BuffetRepository
    {
        private readonly DbHelper _db;

        public BuffetRepository(DbHelper db)
        {
            _db = db;
        }
        public int GetFirstActiveCinemaId()
        {
            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand(
                "SELECT TOP 1 CinemaId FROM Cinemas WHERE IsActive = 1 ORDER BY CinemaId",
                con
            );

            con.Open();
            return (int)cmd.ExecuteScalar();
        }

        public List<dynamic> GetProducts(int cinemaId)
        {
            var list = new List<dynamic>();

            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand(
                "SELECT ProductId, ProductName, Price, Stock FROM BuffetProducts WHERE CinemaId=@CinemaId",
                con
            );
            cmd.Parameters.AddWithValue("@CinemaId", cinemaId);

            con.Open();
            using var rdr = cmd.ExecuteReader();
            while (rdr.Read())
            {
                list.Add(new
                {
                    ProductId = (int)rdr["ProductId"],
                    ProductName = rdr["ProductName"].ToString(),
                    Price = (decimal)rdr["Price"],
                    Stock = (int)rdr["Stock"]
                });
            }

            return list;
        }

        public int CreateSale(int userId, int cinemaId)
        {
            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand(
                @"INSERT INTO BuffetSales (UserId, CinemaId, TotalPrice)
                  OUTPUT INSERTED.SaleId
                  VALUES (@UserId, @CinemaId, 0)",
                con
            );

            cmd.Parameters.AddWithValue("@UserId", userId);
            cmd.Parameters.AddWithValue("@CinemaId", cinemaId);

            con.Open();
            return (int)cmd.ExecuteScalar();
        }

        public void AddSaleDetail(int saleId, int productId, int quantity, decimal unitPrice)
        {
            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand(
                @"INSERT INTO BuffetSaleDetails (SaleId, ProductId, Quantity, UnitPrice)
                  VALUES (@SaleId, @ProductId, @Quantity, @UnitPrice)",
                con
            );

            cmd.Parameters.AddWithValue("@SaleId", saleId);
            cmd.Parameters.AddWithValue("@ProductId", productId);
            cmd.Parameters.AddWithValue("@Quantity", quantity);
            cmd.Parameters.AddWithValue("@UnitPrice", unitPrice);

            con.Open();
            cmd.ExecuteNonQuery();
        }

        public void UpdateTotalPrice(int saleId)
        {
            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand(
                @"UPDATE BuffetSales
                  SET TotalPrice = (
                      SELECT SUM(Quantity * UnitPrice)
                      FROM BuffetSaleDetails
                      WHERE SaleId=@SaleId
                  )
                  WHERE SaleId=@SaleId",
                con
            );

            cmd.Parameters.AddWithValue("@SaleId", saleId);

            con.Open();
            cmd.ExecuteNonQuery();
        }
    }
}

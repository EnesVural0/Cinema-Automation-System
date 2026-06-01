using Microsoft.Data.SqlClient;
using System.Data;
using ErzurumSinemaOtomasyon.Models.Auth;

namespace ErzurumSinemaOtomasyon.Data
{
    public class AuthRepository
    {
        private readonly DbHelper _db;
        public void RegisterUser(string fullName, string email, string password)
        {
            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand(
                @"INSERT INTO Users (FullName, Email, Password, RoleId, IsActive, CreatedDate)
          VALUES (@FullName, @Email, @Password, 2, 1, GETDATE())",
                con
            );

            cmd.Parameters.AddWithValue("@FullName", fullName);
            cmd.Parameters.AddWithValue("@Email", email);
            cmd.Parameters.AddWithValue("@Password", password);

            con.Open();
            cmd.ExecuteNonQuery();
        }

        public AuthRepository(DbHelper db)
        {
            _db = db;
        }

        public dynamic Login(string email, string password)
        {
            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand(
                @"SELECT UserId, RoleId, CinemaId
          FROM Users
          WHERE Email=@Email
            AND Password=@Password
            AND IsActive=1",
                con
            );

            cmd.Parameters.AddWithValue("@Email", email);
            cmd.Parameters.AddWithValue("@Password", password);

            con.Open();
            using var rdr = cmd.ExecuteReader();

            if (!rdr.Read())
                return null;

            return new
            {
                UserId = (int)rdr["UserId"],
                RoleId = (int)rdr["RoleId"],
                CinemaId = rdr["CinemaId"] == DBNull.Value
                    ? null
                    : (int?)rdr["CinemaId"]
            };
        }


    }
}

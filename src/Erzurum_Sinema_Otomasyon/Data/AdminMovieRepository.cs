using Microsoft.Data.SqlClient;

namespace ErzurumSinemaOtomasyon.Data
{
    public class AdminMovieRepository
    {
        private readonly DbHelper _db;

        public AdminMovieRepository(DbHelper db)
        {
            _db = db;
        }

        public void AddMovie(string movieName, int duration, string description)
        {
            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand(
                @"INSERT INTO Movies (MovieName, Duration, Description, IsActive)
                  VALUES (@MovieName, @Duration, @Description, 1)",
                con
            );

            cmd.Parameters.AddWithValue("@MovieName", movieName);
            cmd.Parameters.AddWithValue("@Duration", duration);
            cmd.Parameters.AddWithValue("@Description", description);

            con.Open();
            cmd.ExecuteNonQuery();
        }

        public void DeleteMovie(int movieId)
        {
            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand(
                "DELETE FROM Movies WHERE MovieId=@MovieId",
                con
            );

            cmd.Parameters.AddWithValue("@MovieId", movieId);

            con.Open();
            cmd.ExecuteNonQuery();
        }

        public List<dynamic> GetMovies()
        {
            var list = new List<dynamic>();

            using var con = _db.CreateConnection();
            using var cmd = new SqlCommand(
                "SELECT MovieId, MovieName, Duration, Description, IsActive\r\nFROM Movies\r\n",
                con
            );

            con.Open();
            using var rdr = cmd.ExecuteReader();
            while (rdr.Read())
            {
                list.Add(new
                {
                    MovieId = (int)rdr["MovieId"],
                    MovieName = rdr["MovieName"].ToString(),
                    Duration = (int)rdr["Duration"],
                    Description = rdr["Description"].ToString(),
                    IsActive = (bool)rdr["IsActive"]
                });

            }

            return list;
        }
    }
}

using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;

namespace ErzurumSinemaOtomasyon.Data
{
    public class DbHelper
    {
        private readonly string _cs;

        public DbHelper(IConfiguration configuration)
        {
            _cs = configuration.GetConnectionString("DefaultConnection")
                  ?? throw new InvalidOperationException("DefaultConnection bulunamadı.");
        }

        public SqlConnection CreateConnection() => new SqlConnection(_cs);
    }
}

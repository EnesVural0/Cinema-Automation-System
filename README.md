# Cinema Automation System

A cinema automation web application developed with ASP.NET Core MVC and Microsoft SQL Server. The project includes basic cinema management operations such as movie, session, hall, seat, ticket and buffet processes.

## Features

- User login and role-based authorization
- Admin panel for movie management
- Owner panel for hall and session management
- Movie session listing
- Seat selection and ticket purchasing flow
- Buffet sales module
- SQL Server database scripts
- ER diagram documentation

## Technologies Used

- C#
- ASP.NET Core MVC (.NET 8)
- Microsoft SQL Server
- Microsoft.Data.SqlClient
- HTML, CSS, Bootstrap
- JavaScript
- Visual Studio

## Project Structure

```text
Cinema-Automation-System/
├── src/
│   └── Erzurum_Sinema_Otomasyon/
│       ├── Controllers/
│       ├── Data/
│       ├── Filter/
│       ├── Models/
│       ├── Views/
│       ├── Pages/
│       ├── wwwroot/
│       ├── Program.cs
│       └── Erzurum_Sinema_Otomasyon.csproj
├── database/
│   ├── Database_Objects.sql
│   ├── Test.sql
│   └── Veritabanı_Oluştur.sql
├── docs/
│   └── ER_Diagram.png
├── Erzurum_Sinema_Otomasyon.sln
├── .gitignore
└── README.md
```

## Database Setup

1. Open SQL Server Management Studio.
2. Create the database by running the script in the `database` folder.
3. Update the connection string in `src/Erzurum_Sinema_Otomasyon/appsettings.json` according to your local SQL Server configuration.

Example:

```json
"ConnectionStrings": {
  "DefaultConnection": "Server=YOUR_SERVER_NAME;Database=ErzurumSinemaOtomasyon;Trusted_Connection=True;TrustServerCertificate=True"
}
```

## How to Run

1. Clone the repository:

```bash
git clone https://github.com/your-username/Cinema-Automation-System.git
```

2. Open `Erzurum_Sinema_Otomasyon.sln` with Visual Studio.
3. Restore NuGet packages.
4. Configure the database connection string.
5. Run the project.

## Screenshots

Screenshots can be added to this section after running the project.

## Author

Eyüp Enes Vural

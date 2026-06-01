/* =========================================================
   ERZURUM SÝNEMA OTOMASYONU
   Amaç:
   - Veritabanýný sýfýrdan oluþturmak
   - Tüm tablolarý, iliþkileri ve temel verileri kurmak
   - Canlý sunumda tek script ile sistemi ayaða kaldýrmak
   ========================================================= */

USE master;
GO

/* ---------------------------------------------------------
   VAR OLAN VERÝTABANI KONTROLÜ VE SÝLME
   - Eðer veritabaný daha önce oluþturulmuþsa:
     • Aktif kullanýcý baðlantýlarý sonlandýrýlýr
     • Veritabaný tamamen silinir
   - Böylece temiz bir kurulum saðlanýr
   --------------------------------------------------------- */
IF DB_ID('ErzurumSinemaOtomasyon') IS NOT NULL
BEGIN
    DECLARE @kill NVARCHAR(MAX) = '';

    -- Veritabanýna baðlý aktif session’larý tespit et
    SELECT @kill = @kill + 'KILL ' + CAST(session_id AS NVARCHAR(10)) + ';'
    FROM sys.dm_exec_sessions
    WHERE database_id = DB_ID('ErzurumSinemaOtomasyon');

    -- Aktif baðlantýlarý sonlandýr
    EXEC(@kill);

    -- Veritabanýný sil
    DROP DATABASE ErzurumSinemaOtomasyon;
END
GO

/* ---------------------------------------------------------
   YENÝ VERÝTABANI OLUÞTURMA
   --------------------------------------------------------- */
CREATE DATABASE ErzurumSinemaOtomasyon;
GO

-- Yeni oluþturulan veritabaný kullanýlýr
USE ErzurumSinemaOtomasyon;
GO

/* =========================================================
   TABLO TANIMLARI
   ========================================================= */

/* ---------------------------------------------------------
   ROLLER TABLOSU
   - Sistemdeki kullanýcý rollerini tutar
   - Admin, Kullanýcý ve Firma Sahibi rolleri bulunur
   --------------------------------------------------------- */
CREATE TABLE Roles (
    RoleId INT PRIMARY KEY,
    RoleName NVARCHAR(50) NOT NULL
);

-- Varsayýlan roller eklenir
INSERT INTO Roles VALUES
(1, 'Admin'),
(2, 'Kullanici'),
(3, 'FirmaSahibi');


/* ---------------------------------------------------------
   SÝNEMALAR TABLOSU
   - Sisteme kayýtlý sinema firmalarýný tutar
   - Firma sahibi kullanýcýlar bu tabloyla iliþkilidir
   --------------------------------------------------------- */
CREATE TABLE Cinemas (
    CinemaId INT IDENTITY(1,1) PRIMARY KEY,
    CinemaName NVARCHAR(100) NOT NULL,
    Address NVARCHAR(200),
    City NVARCHAR(50) DEFAULT 'Erzurum',
    IsActive BIT DEFAULT 1
);


/* ---------------------------------------------------------
   KULLANICILAR TABLOSU
   - Sistemdeki tüm kullanýcýlar burada tutulur
   - Kullanýcýlar rol ve (opsiyonel) sinema ile iliþkilidir
   --------------------------------------------------------- */
CREATE TABLE Users (
    UserId INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) UNIQUE NOT NULL,
    Password NVARCHAR(100) NOT NULL,
    RoleId INT NOT NULL,
    CinemaId INT NULL,
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME DEFAULT GETDATE(),

    -- Kullanýcýnýn rolünü belirtir
    CONSTRAINT FK_Users_Roles FOREIGN KEY (RoleId) REFERENCES Roles(RoleId),

    -- Firma sahibi kullanýcýlar için sinema iliþkisi
    CONSTRAINT FK_Users_Cinemas FOREIGN KEY (CinemaId) REFERENCES Cinemas(CinemaId)
);


/* ---------------------------------------------------------
   SALONLAR TABLOSU
   - Her sinemaya ait salonlarý tutar
   - Salonun toplam koltuk sayýsý burada saklanýr
   --------------------------------------------------------- */
CREATE TABLE Halls (
    HallId INT IDENTITY(1,1) PRIMARY KEY,
    CinemaId INT NOT NULL,
    HallName NVARCHAR(50),
    SeatCount INT NOT NULL,

    -- Salonun hangi sinemaya ait olduðunu belirtir
    CONSTRAINT FK_Halls_Cinemas FOREIGN KEY (CinemaId) REFERENCES Cinemas(CinemaId)
);


/* ---------------------------------------------------------
   KOLTUKLAR TABLOSU
   - Salonlara ait koltuk bilgilerini tutar
   - Koltuklar salon eklendiðinde otomatik üretilir
   --------------------------------------------------------- */
CREATE TABLE Seats (
    SeatId INT IDENTITY(1,1) PRIMARY KEY,
    HallId INT NOT NULL,
    SeatNumber NVARCHAR(10) NOT NULL,

    -- Koltuðun hangi salona ait olduðunu belirtir
    CONSTRAINT FK_Seats_Halls FOREIGN KEY (HallId) REFERENCES Halls(HallId)
);


/* ---------------------------------------------------------
   FÝLMLER TABLOSU
   - Sistemde gösterime giren filmler tutulur
   --------------------------------------------------------- */
CREATE TABLE Movies (
    MovieId INT IDENTITY(1,1) PRIMARY KEY,
    MovieName NVARCHAR(100) NOT NULL,
    Duration INT,
    Description NVARCHAR(500),
    IsActive BIT DEFAULT 1
);


/* ---------------------------------------------------------
   SEANSLAR TABLOSU
   - Filmlerin hangi salon ve saatte oynatýlacaðýný tutar
   - Öðrenci ve tam bilet fiyatlarý burada saklanýr
   --------------------------------------------------------- */
CREATE TABLE Sessions (
    SessionId INT IDENTITY(1,1) PRIMARY KEY,
    MovieId INT NOT NULL,
    HallId INT NOT NULL,
    SessionDate DATE NOT NULL,
    SessionTime TIME NOT NULL,
    PriceStudent DECIMAL(10,2) NOT NULL,
    PriceFull DECIMAL(10,2) NOT NULL,

    CONSTRAINT FK_Sessions_Movies FOREIGN KEY (MovieId) REFERENCES Movies(MovieId),
    CONSTRAINT FK_Sessions_Halls FOREIGN KEY (HallId) REFERENCES Halls(HallId)
);


/* ---------------------------------------------------------
   BÝLETLER TABLOSU
   - Kullanýcýlarýn satýn aldýðý biletleri tutar
   - Ayný seans için ayný koltuk bir kez satýlabilir
   --------------------------------------------------------- */
CREATE TABLE Tickets (
    TicketId INT IDENTITY(1,1) PRIMARY KEY,
    SessionId INT NOT NULL,
    SeatId INT NOT NULL,
    UserId INT NOT NULL,
    TicketType NVARCHAR(20) CHECK (TicketType IN ('Student','Full')),
    Price DECIMAL(10,2),
    SaleDate DATETIME DEFAULT GETDATE(),

    CONSTRAINT FK_Tickets_Sessions FOREIGN KEY (SessionId) REFERENCES Sessions(SessionId),
    CONSTRAINT FK_Tickets_Seats FOREIGN KEY (SeatId) REFERENCES Seats(SeatId),
    CONSTRAINT FK_Tickets_Users FOREIGN KEY (UserId) REFERENCES Users(UserId),

    -- Ayný seans + ayný koltuk tekrar satýlamaz
    CONSTRAINT UQ_SessionSeat UNIQUE (SessionId, SeatId)
);


/* ---------------------------------------------------------
   BÜFE ÜRÜNLERÝ TABLOSU
   - Sinemaya ait büfe ürünlerini tutar
   --------------------------------------------------------- */
CREATE TABLE BuffetProducts (
    ProductId INT IDENTITY(1,1) PRIMARY KEY,
    CinemaId INT NOT NULL,
    ProductName NVARCHAR(100),
    Price DECIMAL(10,2),
    Stock INT,

    CONSTRAINT FK_BuffetProducts_Cinemas FOREIGN KEY (CinemaId) REFERENCES Cinemas(CinemaId)
);


/* ---------------------------------------------------------
   BÜFE SATIÞLARI TABLOSU
   - Büfeden yapýlan satýþlarýn ana bilgisini tutar
   --------------------------------------------------------- */
CREATE TABLE BuffetSales (
    SaleId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL,
    CinemaId INT NOT NULL,
    SaleDate DATETIME DEFAULT GETDATE(),
    TotalPrice DECIMAL(10,2),

    CONSTRAINT FK_BuffetSales_Users FOREIGN KEY (UserId) REFERENCES Users(UserId),
    CONSTRAINT FK_BuffetSales_Cinemas FOREIGN KEY (CinemaId) REFERENCES Cinemas(CinemaId)
);


/* ---------------------------------------------------------
   BÜFE SATIÞ DETAYLARI TABLOSU
   - Satýþa ait ürün ve adet bilgilerini tutar
   --------------------------------------------------------- */
CREATE TABLE BuffetSaleDetails (
    DetailId INT IDENTITY(1,1) PRIMARY KEY,
    SaleId INT NOT NULL,
    ProductId INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2),

    CONSTRAINT FK_BuffetSaleDetails_Sales FOREIGN KEY (SaleId) REFERENCES BuffetSales(SaleId),
    CONSTRAINT FK_BuffetSaleDetails_Products FOREIGN KEY (ProductId) REFERENCES BuffetProducts(ProductId)
);

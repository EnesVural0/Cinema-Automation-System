USE ErzurumSinemaOtomasyon;
GO
/* =========================================================
   STORED PROCEDURES
   Amaç:
   - Kullanıcı işlemleri
   - Salon ve seans yönetimi
   - Bilet satış işlemlerini
     merkezi ve güvenli şekilde yapmak
   ========================================================= */

-----------------------------------------------------------
-- SP-1 : sp_UserRegister
-- Amaç:
-- Yeni kullanıcı kaydı oluşturur
-- Aynı email ile ikinci kez kayıt yapılmasını engeller
------------------------------------------------------------
IF OBJECT_ID('dbo.sp_UserRegister','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_UserRegister;
GO

CREATE PROCEDURE dbo.sp_UserRegister
    @FullName NVARCHAR(100),
    @Email NVARCHAR(100),
    @Password NVARCHAR(100),
    @RoleId INT,
    @CinemaId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Email daha önce kayıtlı mı kontrol edilir
    IF EXISTS (SELECT 1 FROM Users WHERE Email = @Email)
    BEGIN
        RAISERROR('Bu email ile kayıtlı kullanıcı zaten var.',16,1);
        RETURN;
    END

    -- Yeni kullanıcı eklenir
    INSERT INTO Users (FullName, Email, Password, RoleId, CinemaId, IsActive)
    VALUES (@FullName, @Email, @Password, @RoleId, @CinemaId, 1);
END;
GO

------------------------------------------------------------
-- SP-2 : sp_UserLogin
-- Amaç:
-- Kullanıcı giriş işlemini kontrol eder
-- Email, şifre ve aktiflik durumuna göre kullanıcıyı doğrular
------------------------------------------------------------
IF OBJECT_ID('dbo.sp_UserLogin','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_UserLogin;
GO

CREATE PROCEDURE dbo.sp_UserLogin
    @Email NVARCHAR(100),
    @Password NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    -- Kullanıcı bilgileri doğru mu kontrol edilir
    IF NOT EXISTS (
        SELECT 1
        FROM Users
        WHERE Email=@Email AND Password=@Password AND IsActive=1
    )
    BEGIN
        RAISERROR('Email veya şifre hatalı.',16,1);
        RETURN;
    END

    -- Giriş başarılıysa kullanıcı bilgileri döndürülür
    SELECT UserId, FullName, Email, RoleId, CinemaId
    FROM Users
    WHERE Email=@Email AND Password=@Password AND IsActive=1;
END;
GO

------------------------------------------------------------
-- SP-3 : sp_HallAdd
-- Amaç:
-- Yeni salon ekler
-- Salon eklendiğinde koltukları otomatik oluşturur
-- Transaction kullanılarak veri tutarlılığı sağlanır
------------------------------------------------------------
IF OBJECT_ID('dbo.sp_HallAdd','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_HallAdd;
GO

CREATE PROCEDURE dbo.sp_HallAdd
    @CinemaId INT,
    @HallName NVARCHAR(50),
    @SeatCount INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRAN;

    BEGIN TRY
        -- Salon eklenir
        INSERT INTO Halls (CinemaId, HallName, SeatCount)
        VALUES (@CinemaId, @HallName, @SeatCount);

        -- Eklenen salonun HallId değeri alınır
        DECLARE @HallId INT = SCOPE_IDENTITY();

        -- Koltuklar A1, A2, A3... şeklinde otomatik oluşturulur
        DECLARE @i INT = 1;

        WHILE @i <= @SeatCount
        BEGIN
            INSERT INTO Seats (HallId, SeatNumber)
            VALUES (@HallId, CONCAT('A', @i));

            SET @i = @i + 1;
        END

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN;
        THROW;
    END CATCH
END;
GO

------------------------------------------------------------
-- SP-4 : sp_SessionAdd
-- Amaç:
-- Filmler için yeni seans tanımlar
-- Seans tarihi, saati ve bilet fiyatları belirlenir
------------------------------------------------------------
IF OBJECT_ID('dbo.sp_SessionAdd','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_SessionAdd;
GO

CREATE PROCEDURE dbo.sp_SessionAdd
    @MovieId INT,
    @HallId INT,
    @SessionDate DATE,
    @SessionTime TIME,
    @PriceStudent DECIMAL(10,2),
    @PriceFull DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Sessions
        (MovieId, HallId, SessionDate, SessionTime, PriceStudent, PriceFull)
    VALUES
        (@MovieId, @HallId, @SessionDate, @SessionTime, @PriceStudent, @PriceFull);
END;
GO

------------------------------------------------------------
-- SP-5 : sp_TicketSell
-- Amaç:
-- Bilet satış işlemini gerçekleştirir
-- Aynı koltuğun aynı seans için tekrar satılmasını engeller
-- UPDLOCK + HOLDLOCK ile concurrency kontrolü yapılır
------------------------------------------------------------
IF OBJECT_ID('dbo.sp_TicketSell','P') IS NOT NULL
    DROP PROCEDURE dbo.sp_TicketSell;
GO

CREATE PROCEDURE dbo.sp_TicketSell
    @SessionId INT,
    @SeatId INT,
    @UserId INT,
    @TicketType NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRAN;

    -- Koltuk daha önce satılmış mı kontrol edilir
    IF EXISTS (
        SELECT 1
        FROM Tickets WITH (UPDLOCK, HOLDLOCK)
        WHERE SessionId=@SessionId AND SeatId=@SeatId
    )
    BEGIN
        ROLLBACK;
        RAISERROR('Bu koltuk daha önce satılmış.',16,1);
        RETURN;
    END

    -- Bilet tipine göre fiyat belirlenir
    DECLARE @Price DECIMAL(10,2);

    IF @TicketType='Student'
        SELECT @Price = PriceStudent FROM Sessions WHERE SessionId=@SessionId;
    ELSE
        SELECT @Price = PriceFull FROM Sessions WHERE SessionId=@SessionId;

    -- Bilet satışı kaydedilir
    INSERT INTO Tickets (SessionId, SeatId, UserId, TicketType, Price)
    VALUES (@SessionId, @SeatId, @UserId, @TicketType, @Price);

    COMMIT;
END;
GO

/* =========================================================
   TRIGGERS
   Amaç:
   - Stok kontrolü
   - Otomatik veri güncelleme
   - Silme işlemlerinde destekleyici kontrol
   ========================================================= */

------------------------------------------------------------
-- TRG-1 : Büfe satışında stok düşürme
------------------------------------------------------------
IF OBJECT_ID('dbo.trg_BuffetStockDecrease','TR') IS NOT NULL
    DROP TRIGGER dbo.trg_BuffetStockDecrease;
GO

CREATE TRIGGER dbo.trg_BuffetStockDecrease
ON BuffetSaleDetails
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE bp
    SET bp.Stock = bp.Stock - i.Quantity
    FROM BuffetProducts bp
    INNER JOIN inserted i ON bp.ProductId = i.ProductId;
END;
GO

------------------------------------------------------------
-- TRG-2 : Negatif stok engelleme
------------------------------------------------------------
IF OBJECT_ID('dbo.trg_PreventNegativeStock','TR') IS NOT NULL
    DROP TRIGGER dbo.trg_PreventNegativeStock;
GO

CREATE TRIGGER dbo.trg_PreventNegativeStock
ON BuffetProducts
AFTER UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE Stock < 0
    )
    BEGIN
        RAISERROR('Stok yetersiz.',16,1);
        ROLLBACK;
    END
END;
GO

------------------------------------------------------------
-- TRG-3 : Film silinince seansları sil
------------------------------------------------------------
IF OBJECT_ID('dbo.trg_DeleteSessionsWhenMovieDeleted','TR') IS NOT NULL
    DROP TRIGGER dbo.trg_DeleteSessionsWhenMovieDeleted;
GO

CREATE TRIGGER dbo.trg_DeleteSessionsWhenMovieDeleted
ON Movies
AFTER DELETE
AS
BEGIN
    DELETE FROM Sessions
    WHERE MovieId IN (SELECT MovieId FROM deleted);
END;
GO

------------------------------------------------------------
-- TRG-4 : Bilet silme log (örnek trigger)
------------------------------------------------------------
IF OBJECT_ID('dbo.trg_TicketDelete_Log','TR') IS NOT NULL
    DROP TRIGGER dbo.trg_TicketDelete_Log;
GO

CREATE TRIGGER dbo.trg_TicketDelete_Log
ON Tickets
AFTER DELETE
AS
BEGIN
    PRINT 'Bilet silindi.';
END;
GO

USE ErzurumSinemaOtomasyon;
GO

DECLARE @CinemaId INT = 1;

-- 1️⃣ Önce satış detaylarını sil
DELETE BSD
FROM BuffetSaleDetails BSD
INNER JOIN BuffetProducts BP ON BSD.ProductId = BP.ProductId
WHERE BP.CinemaId = @CinemaId;

-- 2️⃣ Satışları sil
DELETE FROM BuffetSales
WHERE CinemaId = @CinemaId;

-- 3️⃣ Ürünleri sil
DELETE FROM BuffetProducts
WHERE CinemaId = @CinemaId;
GO


/* =========================================================
   STANDART BÜFE ÜRÜNLERİ
   ========================================================= */

DECLARE @CinemaId INT = 1;  -- TEKRAR TANIMLANDI (ŞART)

INSERT INTO BuffetProducts (CinemaId, ProductName, Price, Stock)
VALUES
(@CinemaId, N'Mısır', 50, 100),
(@CinemaId, N'Su', 10, 200),
(@CinemaId, N'Kola', 35, 150),
(@CinemaId, N'Soda', 20, 120),
(@CinemaId, N'Mete Hocadan +5 puan :)', 0, 999);
GO

/* =========================================================
   VIEW
   Amaç:
   - Film, seans, salon ve sinema bilgilerini
     tek sorguda birleştirmek
   ========================================================= */

IF OBJECT_ID('dbo.vw_MovieSessions','V') IS NOT NULL
    DROP VIEW dbo.vw_MovieSessions;
GO

CREATE VIEW dbo.vw_MovieSessions
AS
SELECT
    s.SessionId,
    c.CinemaName,
    h.HallId,
    h.HallName,
    m.MovieName,
    s.SessionDate,
    s.SessionTime,
    s.PriceStudent,
    s.PriceFull
FROM Sessions s
INNER JOIN Movies m   ON s.MovieId = m.MovieId
INNER JOIN Halls h    ON s.HallId = h.HallId
INNER JOIN Cinemas c  ON h.CinemaId = c.CinemaId
WHERE m.IsActive = 1
  AND c.IsActive = 1;
GO

  /* =========================================================
   FUNCTIONS
   Amaç:
   - Hesaplama ve raporlama işlemlerini
     tekrar kullanılabilir hale getirmek
   ========================================================= */

------------------------------------------------------------
-- FN-1 : fn_GetUserTotalSpending
-- Amaç:
-- Bir kullanıcının toplam harcamasını hesaplar
-- (Bilet + Büfe satışları)
------------------------------------------------------------
IF OBJECT_ID('dbo.fn_GetUserTotalSpending','FN') IS NOT NULL
    DROP FUNCTION dbo.fn_GetUserTotalSpending;
GO

CREATE FUNCTION dbo.fn_GetUserTotalSpending
(
    @UserId INT
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @TotalTicket DECIMAL(10,2);
    DECLARE @TotalBuffet DECIMAL(10,2);

    SELECT @TotalTicket = SUM(Price)
    FROM Tickets
    WHERE UserId = @UserId;

    SELECT @TotalBuffet = SUM(TotalPrice)
    FROM BuffetSales
    WHERE UserId = @UserId;

    RETURN ISNULL(@TotalTicket, 0) + ISNULL(@TotalBuffet, 0);
END;
GO


------------------------------------------------------------
-- FN-2 : fn_GetAvailableSeatCount
-- Amaç:
-- Belirli bir seans için
-- boş kalan koltuk sayısını hesaplar
------------------------------------------------------------
IF OBJECT_ID('dbo.fn_GetAvailableSeatCount','FN') IS NOT NULL
    DROP FUNCTION dbo.fn_GetAvailableSeatCount;
GO

CREATE FUNCTION dbo.fn_GetAvailableSeatCount
(
    @SessionId INT
)
RETURNS INT
AS
BEGIN
    DECLARE @TotalSeats INT;
    DECLARE @SoldSeats INT;

    -- Salonun toplam koltuk sayısı alınır
    SELECT @TotalSeats = H.SeatCount
    FROM Sessions S
    INNER JOIN Halls H ON S.HallId = H.HallId
    WHERE S.SessionId = @SessionId;

    -- Satılan koltuk sayısı hesaplanır
    SELECT @SoldSeats = COUNT(*)
    FROM Tickets
    WHERE SessionId = @SessionId;

    -- Boş koltuk sayısı döndürülür
    RETURN ISNULL(@TotalSeats, 0) - ISNULL(@SoldSeats, 0);
END;
GO


------------------------------------------------------------
-- FN-3 : fn_GetSessionTotalRevenue
-- Amaç:
-- Bir seansın toplam bilet gelirini hesaplar
-- Öğrenci / Tam bilet fiyatlarını dikkate alır
------------------------------------------------------------
IF OBJECT_ID('dbo.fn_GetSessionTotalRevenue','FN') IS NOT NULL
    DROP FUNCTION dbo.fn_GetSessionTotalRevenue;
GO

CREATE FUNCTION dbo.fn_GetSessionTotalRevenue
(
    @SessionId INT
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @TotalRevenue DECIMAL(10,2);

    -- Seansa ait tüm biletlerin toplam geliri
    SELECT @TotalRevenue = SUM(
        CASE T.TicketType
            WHEN 'Student' THEN S.PriceStudent
            WHEN 'Full' THEN S.PriceFull
            ELSE 0
        END
    )
    FROM Tickets T
    INNER JOIN Sessions S ON T.SessionId = S.SessionId
    WHERE T.SessionId = @SessionId;

    RETURN ISNULL(@TotalRevenue, 0);
END;
GO

--birkaç düzenlemeden sonra adaptasyon kodu
ALTER VIEW dbo.vw_MovieSessions
AS
SELECT
    s.SessionId,          
    c.CinemaName,
    h.HallName,
    m.MovieName,
    s.SessionDate,
    s.SessionTime,
    s.PriceStudent,
    s.PriceFull
FROM Sessions s
INNER JOIN Movies m   ON s.MovieId = m.MovieId
INNER JOIN Halls h    ON s.HallId = h.HallId
INNER JOIN Cinemas c  ON h.CinemaId = c.CinemaId
WHERE m.IsActive = 1
  AND c.IsActive = 1;
GO

USE ErzurumSinemaOtomasyon;
GO

ALTER VIEW dbo.vw_MovieSessions
AS
SELECT
    s.SessionId,          -- Repository bunu istiyor
    h.HallId,             -- Repository bunu istiyor (HATA BURADAN)
    c.CinemaName,
    h.HallName,
    m.MovieName,
    s.SessionDate,
    s.SessionTime,
    s.PriceStudent,
    s.PriceFull
FROM Sessions s
INNER JOIN Movies m   ON s.MovieId = m.MovieId
INNER JOIN Halls h    ON s.HallId = h.HallId
INNER JOIN Cinemas c  ON h.CinemaId = c.CinemaId
WHERE m.IsActive = 1
  AND c.IsActive = 1;
GO

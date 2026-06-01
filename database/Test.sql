USE ErzurumSinemaOtomasyon;

/* =========================================================
   TEST 
   ========================================================= */

------------------------------------------------------------
-- 1) SİNEMA
------------------------------------------------------------
DECLARE @CinemaId INT;

IF NOT EXISTS (SELECT 1 FROM Cinemas WHERE CinemaName = 'Cineverse MNG AVM')
BEGIN
    INSERT INTO Cinemas (CinemaName, Address)
    VALUES ('Cineverse MNG AVM', 'Erzurum MNG AVM');
END

SELECT TOP 1 @CinemaId = CinemaId
FROM Cinemas
WHERE CinemaName = 'Cineverse MNG AVM'
ORDER BY CinemaId DESC;


------------------------------------------------------------
-- 2) KULLANICILAR
------------------------------------------------------------
DECLARE @UserId INT, @AdminId INT, @OwnerId INT;

IF NOT EXISTS (SELECT 1 FROM Users WHERE Email = 'enes@ogrenci.com')
    EXEC sp_UserRegister 'Enes Vural','enes@ogrenci.com','1234',2,NULL;

IF NOT EXISTS (SELECT 1 FROM Users WHERE Email = 'admin@sinema.com')
    EXEC sp_UserRegister 'Admin Kullanici','admin@sinema.com','admin123',1,NULL;

IF NOT EXISTS (SELECT 1 FROM Users WHERE Email = 'firma@sinema.com')
    EXEC sp_UserRegister 'MNG AVM Sinema Sahibi','firma@sinema.com','firma123',3,@CinemaId;

SELECT @UserId  = UserId FROM Users WHERE Email='enes@ogrenci.com';
SELECT @AdminId = UserId FROM Users WHERE Email='admin@sinema.com';
SELECT @OwnerId = UserId FROM Users WHERE Email='firma@sinema.com';


------------------------------------------------------------
-- 3) LOGIN (BİLİNÇLİ HATA)
------------------------------------------------------------
BEGIN TRY
    EXEC sp_UserLogin 'enes@ogrenci.com','yanlis';
END TRY
BEGIN CATCH
    PRINT ERROR_MESSAGE();
END CATCH

EXEC sp_UserLogin 'enes@ogrenci.com','1234';


------------------------------------------------------------
-- 4) SALON
------------------------------------------------------------
DECLARE @Hall1Id INT;

IF NOT EXISTS (SELECT 1 FROM Halls WHERE CinemaId=@CinemaId AND HallName='Salon 1')
    EXEC sp_HallAdd @CinemaId,'Salon 1',100;

SELECT TOP 1 @Hall1Id = HallId
FROM Halls
WHERE CinemaId=@CinemaId AND HallName='Salon 1'
ORDER BY HallId DESC;


------------------------------------------------------------
-- 5) KOLTUK
------------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM Seats WHERE HallId=@Hall1Id AND SeatNumber='A1')
BEGIN
    INSERT INTO Seats (HallId,SeatNumber)
    VALUES
    (@Hall1Id,'A1'),
    (@Hall1Id,'A2'),
    (@Hall1Id,'A3'),
    (@Hall1Id,'A4');
END


------------------------------------------------------------
-- 6) FİLM + SEANS
------------------------------------------------------------
DECLARE @MovieId INT, @SessionId INT;

INSERT INTO Movies (MovieName,Duration,Description)
VALUES ('Test Film',120,'Test amaçlı film');

SET @MovieId = SCOPE_IDENTITY();

EXEC sp_SessionAdd @MovieId,@Hall1Id,'2025-01-01','18:00',50,80;

SELECT TOP 1 @SessionId = SessionId
FROM Sessions
WHERE MovieId=@MovieId AND HallId=@Hall1Id
ORDER BY SessionId DESC;


------------------------------------------------------------
-- 7) BİLET
------------------------------------------------------------
DECLARE @SeatId INT;

SELECT TOP 1 @SeatId = SeatId
FROM Seats
WHERE HallId=@Hall1Id
ORDER BY SeatId;

EXEC sp_TicketSell @SessionId,@SeatId,@UserId,'Student';

BEGIN TRY
    EXEC sp_TicketSell @SessionId,@SeatId,@AdminId,'Full';
END TRY
BEGIN CATCH
    PRINT ERROR_MESSAGE();
END CATCH


------------------------------------------------------------
-- 8) BÜFE
------------------------------------------------------------
DECLARE @SaleId INT, @ProductId INT;

IF NOT EXISTS (SELECT 1 FROM BuffetProducts WHERE CinemaId=@CinemaId AND ProductName='Mısır')
    INSERT INTO BuffetProducts (CinemaId,ProductName,Price,Stock)
    VALUES (@CinemaId,'Mısır',70,10);

INSERT INTO BuffetSales (UserId,CinemaId,TotalPrice)
VALUES (@UserId,@CinemaId,0);

SET @SaleId = SCOPE_IDENTITY();

SELECT TOP 1 @ProductId = ProductId
FROM BuffetProducts
WHERE CinemaId=@CinemaId AND ProductName='Mısır'
ORDER BY ProductId DESC;

INSERT INTO BuffetSaleDetails (SaleId,ProductId,Quantity,UnitPrice)
VALUES (@SaleId,@ProductId,3,70);

BEGIN TRY
    INSERT INTO BuffetSaleDetails (SaleId,ProductId,Quantity,UnitPrice)
    VALUES (@SaleId,@ProductId,9999,70);
END TRY
BEGIN CATCH
    PRINT ERROR_MESSAGE();
END CATCH


------------------------------------------------------------
-- 9) VIEW
------------------------------------------------------------
SELECT * FROM vw_MovieSessions;

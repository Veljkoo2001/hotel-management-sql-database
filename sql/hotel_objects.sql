USE HotelManagement;
GO

-- 1. POGLEDI (2 pogleda)

-- Pogled 1: Prikaz aktivnih rezervacija sa podacima o gostima i sobama
CREATE VIEW vw_AktivneRezervacije AS
SELECT 
    r.RezervacijaID,
    g.Ime + ' ' + g.Prezime AS Gost,
    s.BrojSobe,
    s.TipSobe,
    r.DatumPrijave,
    r.DatumOdjave,
    r.BrojGostiju,
    r.UkupnaCena
FROM Rezervacije r
INNER JOIN Gosti g ON r.GostID = g.GostID
INNER JOIN Sobe s ON r.SobaID = s.SobaID
WHERE r.StatusRezervacije = 'Aktivna';

-- Pogled 2: Prikaz ukupne potrošnje po gostu
CREATE VIEW vw_PotrosnjaPoGostu AS
SELECT 
    g.GostID,
    g.Ime + ' ' + g.Prezime AS Gost,
    COUNT(r.RezervacijaID) AS BrojRezervacija,
    SUM(ISNULL(r.UkupnaCena, 0)) AS UkupnoZaSobe,
    SUM(ISNULL(ru.Kolicina * u.Cena, 0)) AS UkupnoZaUsluge,
    SUM(ISNULL(r.UkupnaCena, 0) + ISNULL(ru.Kolicina * u.Cena, 0)) AS UkupnaPotrosnja
FROM Gosti g
LEFT JOIN Rezervacije r ON g.GostID = r.GostID
LEFT JOIN RezervacijeUsluga ru ON r.RezervacijaID = ru.RezervacijaID
LEFT JOIN Usluge u ON ru.UslugaID = u.UslugaID
GROUP BY g.GostID, g.Ime, g.Prezime;

-- 2. KORISNIČKE FUNKCIJE (3 funkcije)

-- Skalarna funkcija: Izračunava broj noćenja za rezervaciju
CREATE FUNCTION fn_BrojNocenja (@RezervacijaID INT)
RETURNS INT
AS
BEGIN
    DECLARE @BrojNocenja INT;
    
    SELECT @BrojNocenja = DATEDIFF(DAY, DatumPrijave, DatumOdjave)
    FROM Rezervacije
    WHERE RezervacijaID = @RezervacijaID;
    
    RETURN @BrojNocenja;
END;

-- Inline table-valued funkcija: Vraća sve rezervacije za određenog gosta
CREATE FUNCTION fn_RezervacijePoGostu (@GostID INT)
RETURNS TABLE
AS
RETURN
    SELECT 
        r.RezervacijaID,
        s.BrojSobe,
        r.DatumPrijave,
        r.DatumOdjave,
        r.BrojGostiju,
        r.UkupnaCena,
        r.StatusRezervacije
    FROM Rezervacije r
    INNER JOIN Sobe s ON r.SobaID = s.SobaID
    WHERE r.GostID = @GostID;

-- Multistatement table-valued funkcija: Vraća statistiku zauzeća soba po mesecima
CREATE FUNCTION fn_StatistikaZauzecaSoba (@Godina INT)
RETURNS @Statistika TABLE
(
    Mesec INT,
    BrojSoba INT,
    BrojRezervacija INT,
    UkupnaZarada DECIMAL(10,2),
    ProsecnaZarada DECIMAL(10,2)
)
AS
BEGIN
    INSERT INTO @Statistika
    SELECT 
        MONTH(r.DatumPrijave) AS Mesec,
        COUNT(DISTINCT r.SobaID) AS BrojSoba,
        COUNT(r.RezervacijaID) AS BrojRezervacija,
        SUM(r.UkupnaCena) AS UkupnaZarada,
        AVG(r.UkupnaCena) AS ProsecnaZarada
    FROM Rezervacije r
    WHERE YEAR(r.DatumPrijave) = @Godina
    GROUP BY MONTH(r.DatumPrijave);
    
    RETURN;
END;

-- 3. USKLADIŠTENE PROCEDURE (3 procedure)

-- Procedura 1: Bez transakcionog bloka sa ulaznim parametrima
-- Dodaje novu rezervaciju
CREATE PROCEDURE sp_DodajRezervaciju
    @GostID INT,
    @SobaID INT,
    @DatumPrijave DATE,
    @DatumOdjave DATE,
    @BrojGostiju INT
AS
BEGIN
    DECLARE @UkupnaCena DECIMAL(10,2);
    
    -- Izračunavanje cene
    SELECT @UkupnaCena = DATEDIFF(DAY, @DatumPrijave, @DatumOdjave) * CenaPoNoci
    FROM Sobe
    WHERE SobaID = @SobaID;
    
    INSERT INTO Rezervacije (GostID, SobaID, DatumPrijave, DatumOdjave, BrojGostiju, UkupnaCena)
    VALUES (@GostID, @SobaID, @DatumPrijave, @DatumOdjave, @BrojGostiju, @UkupnaCena);
    
    -- Ažuriranje statusa sobe
    UPDATE Sobe SET Status = 'Zauzeta' WHERE SobaID = @SobaID;
    
    PRINT 'Rezervacija je uspešno dodata.';
END;

-- Procedura 2: Bez transakcionog bloka sa ulaznim i izlaznim parametrima
-- Vraća ukupnu zaradu za određeni period
CREATE PROCEDURE sp_UkupnaZaradaPeriod
    @DatumOd DATE,
    @DatumDo DATE,
    @UkupnaZarada DECIMAL(10,2) OUTPUT
AS
BEGIN
    SELECT @UkupnaZarada = SUM(r.UkupnaCena + ISNULL(ru.Kolicina * u.Cena, 0))
    FROM Rezervacije r
    LEFT JOIN RezervacijeUsluga ru ON r.RezervacijaID = ru.RezervacijaID
    LEFT JOIN Usluge u ON ru.UslugaID = u.UslugaID
    WHERE r.DatumPrijave BETWEEN @DatumOd AND @DatumDo;
END;

-- Procedura 3: Sa transakcionim blokom i ulaznim parametrima
-- Otkazuje rezervaciju i oslobađa sobu
CREATE PROCEDURE sp_OtkaziRezervaciju
    @RezervacijaID INT
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;
        
        DECLARE @SobaID INT;
        
        -- Pronalaženje sobe za rezervaciju
        SELECT @SobaID = SobaID FROM Rezervacije WHERE RezervacijaID = @RezervacijaID;
        
        IF @SobaID IS NULL
        BEGIN
            RAISERROR('Rezervacija nije pronađena.', 16, 1);
            RETURN;
        END;
        
        -- Ažuriranje statusa rezervacije
        UPDATE Rezervacije 
        SET StatusRezervacije = 'Otkazana' 
        WHERE RezervacijaID = @RezervacijaID;
        
        -- Oslobađanje sobe
        UPDATE Sobe 
        SET Status = 'Slobodna' 
        WHERE SobaID = @SobaID;
        
        COMMIT TRANSACTION;
        PRINT 'Rezervacija je uspešno otkazana.';
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        PRINT 'Došlo je do greške prilikom otkazivanja rezervacije: ' + ERROR_MESSAGE();
    END CATCH;
END;

-- 4. OKIDAČI (2 okidača)

-- Okidač 1: INSERT okidač - Automatsko praćenje promena u tabeli Rezervacije
CREATE TRIGGER tr_Rezervacije_Insert
ON Rezervacije
AFTER INSERT
AS
BEGIN
    DECLARE @BrojRezervacija INT;
    
    SELECT @BrojRezervacija = COUNT(*) FROM inserted;
    PRINT 'Dodato je ' + CAST(@BrojRezervacija AS NVARCHAR(10)) + ' novih rezervacija.';
END;

-- Okidač 2: UPDATE/DELETE okidač - Praćenje promena statusa sobe
CREATE TRIGGER tr_Sobe_UpdateDelete
ON Sobe
AFTER UPDATE, DELETE
AS
BEGIN
    IF UPDATE(Status)
    BEGIN
        DECLARE @SobaID INT, @StariStatus NVARCHAR(20), @NoviStatus NVARCHAR(20);
        
        SELECT 
            @SobaID = i.SobaID, 
            @NoviStatus = i.Status 
        FROM inserted i;
        
        SELECT 
            @StariStatus = d.Status 
        FROM deleted d
        WHERE d.SobaID = @SobaID;
        
        PRINT 'Status sobe ' + CAST(@SobaID AS NVARCHAR(10)) + 
              ' je promenjen sa "' + ISNULL(@StariStatus, 'N/A') + '" na "' + ISNULL(@NoviStatus, 'N/A') + '"';
    END;
END;

-- Testiranje funkcija i procedura
PRINT 'Testiranje skalarne funkcije:';
SELECT dbo.fn_BrojNocenja(1) AS BrojNocenja;

PRINT 'Testiranje inline table-valued funkcije:';
SELECT * FROM dbo.fn_RezervacijePoGostu(1);

PRINT 'Testiranje multistatement table-valued funkcije:';
SELECT * FROM dbo.fn_StatistikaZauzecaSoba(2024);

PRINT 'Testiranje procedure sa izlaznim parametrom:';
DECLARE @Zarada DECIMAL(10,2);
EXEC sp_UkupnaZaradaPeriod '2024-01-01', '2024-12-31', @Zarada OUTPUT;
PRINT 'Ukupna zarada: ' + CAST(@Zarada AS NVARCHAR(20));
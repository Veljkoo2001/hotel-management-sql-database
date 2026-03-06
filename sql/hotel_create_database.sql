-- Kreiranje baze podataka za hotel
CREATE DATABASE HotelManagement;
GO

-- Pokretanje baze podataka za hotel
USE HotelManagement;
GO

-- Kreiranje tabela
CREATE TABLE Gosti (
    GostID INT IDENTITY(1,1) PRIMARY KEY,
    Ime NVARCHAR(50) NOT NULL,
    Prezime NVARCHAR(50) NOT NULL,
    JMBG NVARCHAR(13) UNIQUE,
    BrojTelefona NVARCHAR(20),
    Email NVARCHAR(100),
    Adresa NVARCHAR(200)
);

CREATE TABLE Sobe (
    SobaID INT IDENTITY(1,1) PRIMARY KEY,
    BrojSobe NVARCHAR(10) UNIQUE NOT NULL,
    BrojKreveta INT NOT NULL,
    Sprat INT NOT NULL,
    TipSobe NVARCHAR(20) NOT NULL,
    CenaPoNoci DECIMAL(10,2) NOT NULL,
    Status NVARCHAR(20) DEFAULT 'Slobodna'
);

CREATE TABLE Zaposleni (
    ZaposleniID INT IDENTITY(1,1) PRIMARY KEY,
    Ime NVARCHAR(50) NOT NULL,
    Prezime NVARCHAR(50) NOT NULL,
    Pozicija NVARCHAR(50) NOT NULL,
    DatumZaposlenja DATE NOT NULL,
    Plata DECIMAL(10,2) NOT NULL,
    BrojTelefona NVARCHAR(20)
);

CREATE TABLE Rezervacije (
    RezervacijaID INT IDENTITY(1,1) PRIMARY KEY,
    GostID INT FOREIGN KEY REFERENCES Gosti(GostID),
    SobaID INT FOREIGN KEY REFERENCES Sobe(SobaID),
    DatumPrijave DATE NOT NULL,
    DatumOdjave DATE NOT NULL,
    BrojGostiju INT NOT NULL,
    StatusRezervacije NVARCHAR(20) DEFAULT 'Aktivna',
    DatumRezervacije DATETIME DEFAULT GETDATE(),
    UkupnaCena DECIMAL(10,2)
);

CREATE TABLE Usluge (
    UslugaID INT IDENTITY(1,1) PRIMARY KEY,
    NazivUsluge NVARCHAR(100) NOT NULL,
    Cena DECIMAL(10,2) NOT NULL,
    Opis NVARCHAR(200)
);

CREATE TABLE Racuni (
    RacunID INT IDENTITY(1,1) PRIMARY KEY,
    RezervacijaID INT FOREIGN KEY REFERENCES Rezervacije(RezervacijaID),
    DatumIzdavanja DATE NOT NULL,
    UkupanIznos DECIMAL(10,2) NOT NULL,
    StatusPlacanja NVARCHAR(20) DEFAULT 'Neplaceno',
    NacinPlacanja NVARCHAR(20)
);

CREATE TABLE RezervacijeUsluga (
    RezervacijaUslugaID INT IDENTITY(1,1) PRIMARY KEY,
    RezervacijaID INT FOREIGN KEY REFERENCES Rezervacije(RezervacijaID),
    UslugaID INT FOREIGN KEY REFERENCES Usluge(UslugaID),
    Kolicina INT NOT NULL,
    DatumKoriscenja DATE NOT NULL
);

CREATE TABLE OdrzavanjeSoba (
    OdrzavanjeID INT IDENTITY(1,1) PRIMARY KEY,
    SobaID INT FOREIGN KEY REFERENCES Sobe(SobaID),
    ZaposleniID INT FOREIGN KEY REFERENCES Zaposleni(ZaposleniID),
    DatumOdrzavanja DATE NOT NULL,
    VrstaOdrzavanja NVARCHAR(50) NOT NULL,
    Opis NVARCHAR(200)
);

-- Ubacivanje početnih podataka
INSERT INTO Gosti (Ime, Prezime, JMBG, BrojTelefona, Email, Adresa) VALUES
('Marko', 'Marković', '1234567890123', '0611234567', 'marko@email.com', 'Beograd, Knez Mihailova 1'),
('Ana', 'Anić', '2345678901234', '0622345678', 'ana@email.com', 'Novi Sad, Futoška 2'),
('Ivan', 'Ivanović', '3456789012345', '0633456789', 'ivan@email.com', 'Niš, Obrenovićeva 3');

INSERT INTO Sobe (BrojSobe, BrojKreveta, Sprat, TipSobe, CenaPoNoci, Status) VALUES
('101', 2, 1, 'Standard', 50.00, 'Slobodna'),
('102', 3, 1, 'Porodična', 75.00, 'Slobodna'),
('201', 2, 2, 'Deluxe', 100.00, 'Slobodna'),
('202', 1, 2, 'Single', 40.00, 'Slobodna');

INSERT INTO Zaposleni (Ime, Prezime, Pozicija, DatumZaposlenja, Plata, BrojTelefona) VALUES
('Petar', 'Petrović', 'Recepcioner', '2020-01-15', 600.00, '0644567890'),
('Jelena', 'Jelenić', 'Sobarica', '2019-06-01', 500.00, '0655678901'),
('Milan', 'Milanović', 'Menadžer', '2018-03-10', 1200.00, '0666789012');

INSERT INTO Usluge (NazivUsluge, Cena, Opis) VALUES
('Doručak', 10.00, 'Continental doručak'),
('Ručak', 15.00, 'Trojedni ručak'),
('Večera', 12.00, 'Večernji obrok'),
('SPA tretman', 25.00, 'Relaksirajući SPA tretman'),
('Parking', 5.00, 'Dnevna parking karta');

INSERT INTO Rezervacije (GostID, SobaID, DatumPrijave, DatumOdjave, BrojGostiju, StatusRezervacije, UkupnaCena) VALUES
(1, 1, '2024-01-15', '2024-01-20', 2, 'Aktivna', 250.00),
(2, 2, '2024-01-16', '2024-01-18', 3, 'Aktivna', 150.00);

INSERT INTO RezervacijeUsluga (RezervacijaID, UslugaID, Kolicina, DatumKoriscenja) VALUES
(1, 1, 5, '2024-01-15'),
(1, 4, 1, '2024-01-16'),
(2, 2, 2, '2024-01-16');

INSERT INTO Racuni (RezervacijaID, DatumIzdavanja, UkupanIznos, StatusPlacanja, NacinPlacanja) VALUES
(1, '2024-01-20', 320.00, 'Neplaceno', 'Gotovina'),
(2, '2024-01-18', 180.00, 'Placeno', 'Kartica');

INSERT INTO OdrzavanjeSoba (SobaID, ZaposleniID, DatumOdrzavanja, VrstaOdrzavanja, Opis) VALUES
(1, 2, '2024-01-14', 'Čišćenje', 'Redovno čišćenje sobe'),
(2, 2, '2024-01-14', 'Čišćenje', 'Redovno čišćenje sobe');
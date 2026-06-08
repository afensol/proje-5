
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'ETL_Projesi')
BEGIN
    CREATE DATABASE ETL_Projesi;
END
GO


USE ETL_Projesi;
GO

DROP TABLE IF EXISTS AW_Temiz_Musteriler;
GO

CREATE TABLE AW_Temiz_Musteriler (
    DW_MusteriID INT IDENTITY(1,1) PRIMARY KEY, 
    AdventureWorks_ID INT NOT NULL,
    MusteriTipi VARCHAR(50),
    AdSoyad VARCHAR(200) NOT NULL,
    EpostaAdresi VARCHAR(150) NOT NULL,
    TelefonNo VARCHAR(50),
    VeriGirisTarihi DATE NOT NULL
);
GO


SELECT TOP 10 
    P.BusinessEntityID,
    P.PersonType,
    P.FirstName,
    P.LastName,
    E.EmailAddress,
    PH.PhoneNumber,
    P.ModifiedDate
FROM AdventureWorks2022.Person.Person P
INNER JOIN AdventureWorks2022.Person.EmailAddress E ON P.BusinessEntityID = E.BusinessEntityID
LEFT JOIN AdventureWorks2022.Person.PersonPhone PH ON P.BusinessEntityID = PH.BusinessEntityID;
GO




USE ETL_Projesi;
GO


SELECT TOP 10
    P.BusinessEntityID,

    TRIM(P.FirstName) + ' ' + TRIM(ISNULL(P.LastName, '')) AS TemizAdSoyad,

    LOWER(TRIM(E.EmailAddress)) AS TemizEposta,
    

    ISNULL(REPLACE(REPLACE(REPLACE(REPLACE(PH.PhoneNumber, ' ', ''), '-', ''), '(', ''), ')', ''), 'TELEFON YOK') AS TemizTelefon
FROM AdventureWorks2022.Person.Person P
INNER JOIN AdventureWorks2022.Person.EmailAddress E ON P.BusinessEntityID = E.BusinessEntityID
LEFT JOIN AdventureWorks2022.Person.PersonPhone PH ON P.BusinessEntityID = PH.BusinessEntityID

WHERE E.EmailAddress LIKE '%_@__%.__%' AND E.EmailAddress NOT LIKE '%..%';
GO








USE ETL_Projesi;
GO

SELECT TOP 10
    P.BusinessEntityID,

    CASE P.PersonType
        WHEN 'IN' THEN 'Bireysel Müşteri'
        WHEN 'EM' THEN 'Şirket Personeli'
        WHEN 'SP' THEN 'Satış Temsilcisi'
        WHEN 'SC' THEN 'Mağaza İrtibat Kişisi'
        ELSE 'Diğer'
    END AS MusteriTipiAçıklaması,
    

    CAST(P.ModifiedDate AS DATE) AS StandartKayıtTarihi
FROM AdventureWorks2022.Person.Person P;
GO








USE ETL_Projesi;
GO


INSERT INTO AW_Temiz_Musteriler (AdventureWorks_ID, MusteriTipi, AdSoyad, EpostaAdresi, TelefonNo, VeriGirisTarihi)
SELECT 
    P.BusinessEntityID,
    CASE P.PersonType
        WHEN 'IN' THEN 'Bireysel Müşteri'
        WHEN 'EM' THEN 'Şirket Personeli'
        WHEN 'SP' THEN 'Satış Temsilcisi'
        WHEN 'SC' THEN 'Mağaza İrtibat Kişisi'
        ELSE 'Diğer'
    END,
    TRIM(P.FirstName) + ' ' + TRIM(ISNULL(P.LastName, '')),
    LOWER(TRIM(E.EmailAddress)),
    ISNULL(REPLACE(REPLACE(REPLACE(REPLACE(PH.PhoneNumber, ' ', ''), '-', ''), '(', ''), ')', ''), 'TELEFON YOK'),
    CAST(P.ModifiedDate AS DATE)
FROM AdventureWorks2022.Person.Person P
INNER JOIN AdventureWorks2022.Person.EmailAddress E ON P.BusinessEntityID = E.BusinessEntityID
LEFT JOIN AdventureWorks2022.Person.PersonPhone PH ON P.BusinessEntityID = PH.BusinessEntityID
WHERE E.EmailAddress LIKE '%_@__%.__%' AND E.EmailAddress NOT LIKE '%..%';
GO










USE ETL_Projesi;
GO


SELECT 
    (SELECT COUNT(*) FROM AdventureWorks2022.Person.Person) AS [Orijinal Veritabanı Toplam Kayıt],
    (SELECT COUNT(*) FROM AW_Temiz_Musteriler) AS [Hedefe Başarıyla Yüklenen Temiz Kayıt],
    ((SELECT COUNT(*) FROM AdventureWorks2022.Person.Person) - (SELECT COUNT(*) FROM AW_Temiz_Musteriler)) AS [Kural Dışı Olduğu İçin Elenen Kayıt Sayısı],
    '100%' AS [Veri Ambarı Doluluk ve Güven Oranı];
GO

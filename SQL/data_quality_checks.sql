
/*
PROJECT: E-Commerce Sales Analysis
STAGE: Data Quality Checks
DATABASE: ECommerceSalesAnalysis
*/

USE ECommerceSalesAnalysis;
GO

--------------------------------------------------
-- 1. CHECK DUPLICATE ORDER IDs
--------------------------------------------------

SELECT
    OrderID,
    COUNT(*) AS OrderID_Count
FROM dbo.SatisVerisi
GROUP BY OrderID
HAVING COUNT(*) > 1;


--------------------------------------------------
-- 2. CHECK MISSING VALUES
--------------------------------------------------

SELECT
    COUNT(*) AS TotalRows,
    COUNT(OrderID) AS NonNullOrderIDs,
    COUNT(*) - COUNT(OrderID) AS NullOrderIDs,
    COUNT(*) - COUNT(Tarih) AS NullTarih,
    COUNT(*) - COUNT(Ürün) AS NullÜrün,
    COUNT(*) - COUNT(Kategori) AS NullKategori,
    COUNT(*) - COUNT(Adet) AS NullAdet,
    COUNT(*) - COUNT(BirimFiyat) AS NullBirimFiyat,
    COUNT(*) - COUNT(Şehir) AS NullŞehir,
    COUNT(*) - COUNT(ToplamTutar) AS NullToplamTutar,

    CASE
        WHEN
            COUNT(*) - COUNT(OrderID) = 0 AND
            COUNT(*) - COUNT(Tarih) = 0 AND
            COUNT(*) - COUNT(Ürün) = 0 AND
            COUNT(*) - COUNT(Kategori) = 0 AND
            COUNT(*) - COUNT(Adet) = 0 AND
            COUNT(*) - COUNT(BirimFiyat) = 0 AND
            COUNT(*) - COUNT(Şehir) = 0 AND
            COUNT(*) - COUNT(ToplamTutar) = 0
        THEN 'NO'
        ELSE 'YES'
    END AS HasNullValues

FROM dbo.SatisVerisi;


--------------------------------------------------
-- 3. CHECK DATA CONSISTENCY
--------------------------------------------------

-- 3.1 CHECK INVALID QUANTITIES

SELECT *
FROM dbo.SatisVerisi
WHERE Adet <= 0;


-- 3.2 CHECK NEGATIVE PRICES

SELECT *
FROM dbo.SatisVerisi
WHERE BirimFiyat < 0;


-- 3.3 VERIFY TOTAL AMOUNTS

SELECT
    OrderID,
    Adet,
    BirimFiyat,
    ToplamTutar
FROM dbo.SatisVerisi
WHERE Adet * BirimFiyat <> ToplamTutar;


--------------------------------------------------
-- 4. CHECK DATE VALIDITY
--------------------------------------------------

SELECT
    MIN(Tarih) AS EarliestDate,
    MAX(Tarih) AS LatestDate
FROM dbo.SatisVerisi;


--------------------------------------------------
-- 5. CHECK FUTURE DATES
--------------------------------------------------

SELECT *
FROM dbo.SatisVerisi
WHERE Tarih > GETDATE();


--------------------------------------------------
-- 6. CHECK DUPLICATE RECORDS
--------------------------------------------------

SELECT
    OrderID,
    Tarih,
    Ürün,
    Kategori,
    Adet,
    BirimFiyat,
    Şehir,
    ToplamTutar,
    COUNT(*) AS DuplicateCount
FROM dbo.SatisVerisi
GROUP BY
    OrderID,
    Tarih,
    Ürün,
    Kategori,
    Adet,
    BirimFiyat,
    Şehir,
    ToplamTutar
HAVING COUNT(*) > 1;

SELECT nazwa, cena FROM produkty
WHERE cena > 200 ORDER BY cena DESC, id;

SELECT imie, nazwisko, miasto FROM klienci
WHERE miasto IN ('Wroclaw', 'Poznan') ORDER BY miasto, nazwisko, imie, id;

SELECT nazwa, cena FROM produkty ORDER BY cena, id LIMIT 10;

SELECT * FROM zamowienia
WHERE status = 'anulowane' ORDER BY data_zamowienia DESC, id DESC;

SELECT * FROM produkty WHERE nazwa LIKE 'P%' ORDER BY nazwa, id;

SELECT * FROM produkty WHERE ilosc_magazyn < 5 ORDER BY ilosc_magazyn, id;

SELECT * FROM klienci
WHERE data_rejestracji > CURRENT_DATE - INTERVAL '500 days'
ORDER BY data_rejestracji DESC, id;

WITH najdrozsze AS (
    SELECT id, nazwa, cena FROM produkty ORDER BY cena DESC, id LIMIT 5
), najtansze AS (
    SELECT id, nazwa, cena FROM produkty ORDER BY cena, id LIMIT 5
), zestawienie AS (
    SELECT 1 AS grupa, id, nazwa, cena FROM najdrozsze
    UNION ALL
    SELECT 2, id, nazwa, cena FROM najtansze
)
SELECT CASE grupa WHEN 1 THEN 'najdroższe' ELSE 'najtańsze' END AS zestaw,
       nazwa, cena
FROM zestawienie
ORDER BY grupa, CASE grupa WHEN 1 THEN -cena ELSE cena END, id;

SELECT * FROM produkty
WHERE data_dodania >= CURRENT_DATE - INTERVAL '30 days'
ORDER BY data_dodania DESC, id;

SELECT DISTINCT miasto FROM klienci ORDER BY miasto;

SELECT nazwisko, UPPER(nazwisko) AS nazwisko_wielkimi_literami
FROM klienci ORDER BY id;

SELECT nazwa, cena, ROUND(cena) AS cena_zaokraglona
FROM produkty WHERE ROUND(cena) BETWEEN 90 AND 110 ORDER BY cena, id;

SELECT * FROM klienci
WHERE nazwisko LIKE '%ski' OR imie LIKE 'A%'
ORDER BY nazwisko, imie, id;

SELECT * FROM zamowienia ORDER BY data_zamowienia, id LIMIT 5;

SELECT * FROM produkty WHERE cena NOT BETWEEN 100 AND 300 ORDER BY cena, id;

SELECT nazwa, CURRENT_DATE - data_dodania AS dni_od_dodania
FROM produkty ORDER BY dni_od_dodania DESC, id;

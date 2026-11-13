UPDATE produkty p
SET ilosc_magazyn = p.ilosc_magazyn + 50
FROM kategorie k
WHERE p.kategoria_id = k.id AND k.nazwa = 'Elektronika'
RETURNING p.id, p.nazwa, p.ilosc_magazyn - 50 AS stan_przed, p.ilosc_magazyn AS stan_po;

WITH usuniete AS (
    DELETE FROM pozycje_zamowien p
    USING zamowienia z
    WHERE p.zamowienie_id = z.id AND p.ilosc = 1
      AND z.data_zamowienia < CURRENT_DATE - 180
    RETURNING p.id
)
SELECT COUNT(*) AS usuniete_pozycje FROM usuniete;

BEGIN;

WITH nowe AS (
    INSERT INTO zamowienia (klient_id, status)
    VALUES (1, 'nowe')
    RETURNING id
)
INSERT INTO pozycje_zamowien (zamowienie_id, produkt_id, ilosc, cena_jednostkowa)
SELECT nowe.id, p.id, 1, p.cena
FROM nowe CROSS JOIN produkty p
WHERE p.id IN (1, 2)
RETURNING zamowienie_id, produkt_id, ilosc;

COMMIT;

SELECT k.id, k.imie, k.nazwisko, COUNT(z.id) AS liczba_zamowien
FROM klienci k JOIN zamowienia z ON z.klient_id = k.id
GROUP BY k.id ORDER BY k.id LIMIT 1;

DO $$
BEGIN
    DELETE FROM klienci
    WHERE id = (SELECT MIN(klient_id) FROM zamowienia);
    RAISE EXCEPTION 'Oczekiwano błędu FOREIGN KEY';
EXCEPTION WHEN foreign_key_violation THEN
    RAISE NOTICE '[%] %', SQLSTATE, SQLERRM;
END $$;


BEGIN;

CREATE TABLE regaly_test (
    id INTEGER PRIMARY KEY,
    oznaczenie VARCHAR(20) NOT NULL
);
CREATE TABLE etykiety_regalow_test (
    id INTEGER PRIMARY KEY,
    regal_id INTEGER NOT NULL REFERENCES regaly_test(id) ON DELETE CASCADE
);
CREATE TABLE karty_inwentaryzacji_test (
    id INTEGER PRIMARY KEY,
    regal_id INTEGER REFERENCES regaly_test(id) ON DELETE SET NULL
);

INSERT INTO regaly_test VALUES (1, 'A-01');
INSERT INTO etykiety_regalow_test VALUES (1, 1);
INSERT INTO karty_inwentaryzacji_test VALUES (1, 1);

SELECT (SELECT COUNT(*) FROM etykiety_regalow_test) AS etykiety_przed,
       (SELECT regal_id FROM karty_inwentaryzacji_test WHERE id = 1) AS regal_karty_przed;

DELETE FROM regaly_test WHERE id = 1;

SELECT (SELECT COUNT(*) FROM etykiety_regalow_test) AS etykiety_po,
       k.id AS zachowana_karta, k.regal_id AS regal_karty_po
FROM karty_inwentaryzacji_test k;

COMMIT;

WITH zmienione AS (
    UPDATE zamowienia SET status = 'w realizacji'
    WHERE status = 'nowe' AND data_zamowienia < CURRENT_DATE - 7
    RETURNING id
)
SELECT COUNT(*) AS zmienione_zamowienia FROM zmienione;

BEGIN;

WITH usuniete AS (
    DELETE FROM pozycje_zamowien pz
    USING produkty p
    WHERE pz.produkt_id = p.id AND p.ilosc_magazyn < 5
    RETURNING pz.id
)
SELECT COUNT(*) AS pozycje_do_usuniecia FROM usuniete;

ROLLBACK;

SELECT COUNT(*) AS zamowienia_przed FROM zamowienia;

BEGIN;

WITH nowe AS (
    INSERT INTO zamowienia (klient_id, status)
    VALUES (2, 'nowe')
    RETURNING id
)
INSERT INTO pozycje_zamowien (zamowienie_id, produkt_id, ilosc, cena_jednostkowa)
SELECT nowe.id, p.id, 2, p.cena
FROM nowe CROSS JOIN produkty p
WHERE p.id IN (3, 4)
RETURNING zamowienie_id, produkt_id, ilosc;

COMMIT;

SELECT COUNT(*) AS zamowienia_po_commit FROM zamowienia;

BEGIN;

WITH nowe AS (
    INSERT INTO zamowienia (klient_id, status)
    VALUES (2, 'nowe')
    RETURNING id
)
INSERT INTO pozycje_zamowien (zamowienie_id, produkt_id, ilosc, cena_jednostkowa)
SELECT nowe.id, p.id, 2, p.cena FROM nowe CROSS JOIN produkty p WHERE p.id = 3
RETURNING zamowienie_id, produkt_id;

DO $$
BEGIN
    INSERT INTO pozycje_zamowien (zamowienie_id, produkt_id, ilosc, cena_jednostkowa)
    VALUES (currval(pg_get_serial_sequence('zamowienia', 'id')), -1, 2, 10.00);
    RAISE EXCEPTION 'Oczekiwano błędu FOREIGN KEY';
EXCEPTION WHEN foreign_key_violation THEN
    RAISE NOTICE '[%] %', SQLSTATE, SQLERRM;
END $$;

ROLLBACK;

SELECT COUNT(*) AS zamowienia_po_rollback FROM zamowienia;

SELECT id, klient_id, status
FROM zamowienia
ORDER BY id DESC
LIMIT 2;


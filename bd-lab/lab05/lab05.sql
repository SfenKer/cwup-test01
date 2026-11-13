BEGIN;

CREATE TABLE recenzje (
    id SERIAL PRIMARY KEY,
    produkt_id INTEGER NOT NULL REFERENCES produkty(id),
    klient_id INTEGER NOT NULL REFERENCES klienci(id),
    ocena SMALLINT NOT NULL,
    tresc VARCHAR(255)
);

ALTER TABLE recenzje ADD COLUMN data_dodania DATE NOT NULL DEFAULT CURRENT_DATE;
ALTER TABLE recenzje ALTER COLUMN tresc TYPE TEXT;
ALTER TABLE recenzje RENAME COLUMN tresc TO komentarz;
ALTER TABLE recenzje ADD CONSTRAINT recenzje_ocena_check CHECK (ocena BETWEEN 1 AND 5);
ALTER TABLE recenzje ADD CONSTRAINT recenzje_klient_produkt_unique UNIQUE (klient_id, produkt_id);

INSERT INTO recenzje (produkt_id, klient_id, ocena, komentarz)
VALUES (1, 1, 5, 'Produkt zgodny z opisem.');

COMMIT;

DO $$
BEGIN
    BEGIN
        INSERT INTO recenzje (produkt_id, klient_id, ocena) VALUES (1, 2, 6);
        RAISE EXCEPTION 'Oczekiwano błędu CHECK';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE '[%] %', SQLSTATE, SQLERRM;
    END;

    BEGIN
        INSERT INTO recenzje (produkt_id, klient_id, ocena) VALUES (1, 1, 4);
        RAISE EXCEPTION 'Oczekiwano błędu UNIQUE';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE '[%] %', SQLSTATE, SQLERRM;
    END;
END $$;

SELECT * FROM sprzedaz_flat ORDER BY id LIMIT 20;

SELECT COUNT(*) AS wiersze,
       COUNT(DISTINCT klient_email) AS unikalni_klienci,
       COUNT(*) - COUNT(DISTINCT klient_email) AS powtorzenia_klientow
FROM sprzedaz_flat;

BEGIN;

CREATE TABLE nabywcy (
    id SERIAL PRIMARY KEY,
    imie VARCHAR(50) NOT NULL,
    nazwisko VARCHAR(50) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    miasto VARCHAR(100) NOT NULL
);

CREATE TABLE grupy_towarow (
    id SERIAL PRIMARY KEY,
    nazwa VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE towary (
    id SERIAL PRIMARY KEY,
    nazwa VARCHAR(150) NOT NULL UNIQUE,
    grupa_id INTEGER NOT NULL REFERENCES grupy_towarow(id),
    cena NUMERIC(10,2) NOT NULL CHECK (cena > 0)
);

CREATE TABLE transakcje_sprzedazy (
    id INTEGER PRIMARY KEY,
    nabywca_id INTEGER NOT NULL REFERENCES nabywcy(id),
    towar_id INTEGER NOT NULL REFERENCES towary(id),
    data_sprzedazy DATE NOT NULL,
    ilosc INTEGER NOT NULL CHECK (ilosc > 0)
);

INSERT INTO nabywcy (imie, nazwisko, email, miasto)
SELECT DISTINCT klient_imie, klient_nazwisko, klient_email, klient_miasto
FROM sprzedaz_flat
ORDER BY klient_email;

INSERT INTO grupy_towarow (nazwa)
SELECT DISTINCT produkt_kategoria FROM sprzedaz_flat ORDER BY produkt_kategoria;

INSERT INTO towary (nazwa, grupa_id, cena)
SELECT DISTINCT s.produkt_nazwa, g.id, s.produkt_cena
FROM sprzedaz_flat s
JOIN grupy_towarow g ON g.nazwa = s.produkt_kategoria
ORDER BY s.produkt_nazwa;

INSERT INTO transakcje_sprzedazy (id, nabywca_id, towar_id, data_sprzedazy, ilosc)
SELECT s.id, n.id, t.id, s.data_sprzedazy, s.ilosc
FROM sprzedaz_flat s
JOIN nabywcy n ON n.email = s.klient_email
JOIN towary t ON t.nazwa = s.produkt_nazwa
ORDER BY s.id;

COMMIT;

SELECT (SELECT COUNT(*) FROM sprzedaz_flat) AS wiersze_zrodlowe,
       (SELECT COUNT(*) FROM transakcje_sprzedazy) AS wiersze_sprzedazy,
       (SELECT COUNT(*) FROM nabywcy) AS nabywcy,
       (SELECT COUNT(*) FROM towary) AS towary,
       (SELECT COUNT(*) FROM grupy_towarow) AS grupy_towarow;

WITH odtworzona AS (
    SELECT s.id, n.imie, n.nazwisko, n.email, n.miasto, t.nazwa,
           g.nazwa AS kategoria, t.cena, s.data_sprzedazy, s.ilosc
    FROM transakcje_sprzedazy s
    JOIN nabywcy n ON n.id = s.nabywca_id
    JOIN towary t ON t.id = s.towar_id
    JOIN grupy_towarow g ON g.id = t.grupa_id
)
SELECT (SELECT COUNT(*) FROM (TABLE sprzedaz_flat EXCEPT ALL TABLE odtworzona) brak) AS braki,
       (SELECT COUNT(*) FROM (TABLE odtworzona EXCEPT ALL TABLE sprzedaz_flat) nadmiar) AS nadmiar;
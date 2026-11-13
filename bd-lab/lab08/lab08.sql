SELECT id, nazwa FROM produkty WHERE id BETWEEN 1 AND 6 ORDER BY id;

BEGIN;

CREATE TABLE zestawy (
    id SERIAL PRIMARY KEY,
    nazwa VARCHAR(100) NOT NULL UNIQUE,
    opis TEXT
);

CREATE TABLE zestawy_produkty (
    zestaw_id INTEGER NOT NULL REFERENCES zestawy(id) ON DELETE CASCADE,
    produkt_id INTEGER NOT NULL REFERENCES produkty(id),
    ilosc INTEGER NOT NULL DEFAULT 1 CHECK (ilosc > 0),
    PRIMARY KEY (zestaw_id, produkt_id)
);

INSERT INTO zestawy (nazwa, opis) VALUES
    ('Zestaw 1', 'Pierwszy zestaw testowy'),
    ('Zestaw 2', 'Drugi zestaw testowy'),
    ('Zestaw 3', NULL),
    ('Zestaw 4', 'Czwarty zestaw testowy'),
    ('Zestaw 5', 'Zestaw bez przypisanych produktów');

INSERT INTO zestawy_produkty (zestaw_id, produkt_id, ilosc)
SELECT z.id, d.produkt_id, d.ilosc
FROM (VALUES
    ('Zestaw 1', 1, 1), ('Zestaw 1', 2, 2), ('Zestaw 1', 3, 1),
    ('Zestaw 2', 1, 1), ('Zestaw 2', 4, 1),
    ('Zestaw 3', 2, 1), ('Zestaw 3', 5, 2),
    ('Zestaw 4', 4, 2), ('Zestaw 4', 6, 1)
) AS d(nazwa_zestawu, produkt_id, ilosc)
JOIN zestawy z ON z.nazwa = d.nazwa_zestawu;

COMMIT;

DO $$
BEGIN
    BEGIN
        INSERT INTO zestawy_produkty (zestaw_id, produkt_id) VALUES (1, -1);
        RAISE EXCEPTION 'Oczekiwano błędu FOREIGN KEY';
    EXCEPTION WHEN foreign_key_violation THEN
        RAISE NOTICE '[%] %', SQLSTATE, SQLERRM;
    END;
    BEGIN
        INSERT INTO zestawy_produkty (zestaw_id, produkt_id) VALUES (1, 1);
        RAISE EXCEPTION 'Oczekiwano błędu PRIMARY KEY';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE '[%] %', SQLSTATE, SQLERRM;
    END;
    BEGIN
        INSERT INTO zestawy (nazwa) VALUES (NULL);
        RAISE EXCEPTION 'Oczekiwano błędu NOT NULL';
    EXCEPTION WHEN not_null_violation THEN
        RAISE NOTICE '[%] %', SQLSTATE, SQLERRM;
    END;
    BEGIN
        INSERT INTO zestawy_produkty (zestaw_id, produkt_id, ilosc) VALUES (1, 6, 0);
        RAISE EXCEPTION 'Oczekiwano błędu CHECK';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE '[%] %', SQLSTATE, SQLERRM;
    END;
END $$;

SELECT z.nazwa AS zestaw, p.nazwa AS produkt, zp.ilosc,
       p.cena AS cena_jednostkowa, zp.ilosc * p.cena AS wartosc_pozycji
FROM zestawy z
JOIN zestawy_produkty zp ON zp.zestaw_id = z.id
JOIN produkty p ON p.id = zp.produkt_id
ORDER BY z.id, p.id;

SELECT z.nazwa AS zestaw, COUNT(zp.produkt_id) AS rozne_produkty,
       COALESCE(SUM(zp.ilosc * p.cena), 0.00) AS wartosc_zestawu
FROM zestawy z
LEFT JOIN zestawy_produkty zp ON zp.zestaw_id = z.id
LEFT JOIN produkty p ON p.id = zp.produkt_id
GROUP BY z.id, z.nazwa ORDER BY z.id;


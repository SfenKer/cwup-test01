BEGIN;

CREATE TABLE stacje (
    id SERIAL PRIMARY KEY,
    nazwa VARCHAR(100) NOT NULL UNIQUE,
    adres VARCHAR(150) NOT NULL
);

CREATE TABLE rowery (
    id SERIAL PRIMARY KEY,
    kod VARCHAR(12) NOT NULL UNIQUE,
    typ VARCHAR(30) NOT NULL,
    stacja_id INTEGER NOT NULL REFERENCES stacje(id),
    stawka_godzinowa NUMERIC(6,2) NOT NULL CHECK (stawka_godzinowa > 0),
    data_zakupu DATE NOT NULL,
    dostepny BOOLEAN NOT NULL DEFAULT TRUE
);

INSERT INTO stacje (nazwa, adres) VALUES
    ('Rynek', 'Rynek 1'),
    ('Dworzec', 'ul. Dworcowa 7'),
    ('Park Zachodni', 'ul. Parkowa 3'),
    ('Stadion', 'ul. Sportowa 12'),
    ('Biblioteka', 'ul. Szkolna 8'),
    ('Ratusz', 'pl. Ratuszowy 2'),
    ('Basen', 'ul. Pływacka 5'),
    ('Muzeum', 'ul. Zamkowa 10'),
    ('Osiedle Leśne', 'ul. Leśna 11'),
    ('Bulwary', 'ul. Nadbrzeżna 6');

INSERT INTO rowery (kod, typ, stacja_id, stawka_godzinowa, data_zakupu, dostepny)
SELECT dane.kod, dane.typ, stacje.id, dane.stawka, dane.data_zakupu, dane.dostepny
FROM (VALUES
    ('R-101', 'miejski', 'Rynek', 8.00, DATE '2025-03-01', TRUE),
    ('R-102', 'miejski', 'Rynek', 8.00, DATE '2025-03-01', FALSE),
    ('R-103', 'elektryczny', 'Dworzec', 18.00, DATE '2025-04-12', TRUE),
    ('R-104', 'trekkingowy', 'Park Zachodni', 12.00, DATE '2025-05-08', TRUE),
    ('R-105', 'górski', 'Stadion', 14.00, DATE '2025-06-16', TRUE),
    ('R-106', 'miejski', 'Biblioteka', 8.00, DATE '2025-07-05', TRUE),
    ('R-107', 'składany', 'Ratusz', 10.00, DATE '2025-08-22', FALSE),
    ('R-108', 'miejski', 'Basen', 8.00, DATE '2025-09-10', TRUE),
    ('R-109', 'elektryczny', 'Muzeum', 18.00, DATE '2026-02-15', TRUE),
    ('R-110', 'górski', 'Osiedle Leśne', 14.00, DATE '2026-03-11', FALSE),
    ('R-111', 'trekkingowy', 'Bulwary', 12.00, DATE '2026-03-20', TRUE),
    ('R-112', 'elektryczny', 'Bulwary', 18.00, DATE '2026-04-09', TRUE)
) AS dane(kod, typ, stacja, stawka, data_zakupu, dostepny)
JOIN stacje ON stacje.nazwa = dane.stacja
ORDER BY dane.kod;

COMMIT;

SELECT * FROM stacje ORDER BY id;

SELECT * FROM rowery ORDER BY id;

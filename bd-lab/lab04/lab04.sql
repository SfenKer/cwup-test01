SELECT z.id, z.data_zamowienia, z.status, k.imie, k.nazwisko
FROM zamowienia z JOIN klienci k ON k.id = z.klient_id
ORDER BY z.id;

SELECT k.nazwa AS kategoria, ROUND(AVG(p.cena), 2) AS srednia_cena
FROM kategorie k LEFT JOIN produkty p ON p.kategoria_id = k.id
GROUP BY k.id, k.nazwa ORDER BY k.nazwa, k.id;

SELECT k.id, k.imie, k.nazwisko, SUM(pz.ilosc * pz.cena_jednostkowa) AS suma_zamowien
FROM klienci k
JOIN zamowienia z ON z.klient_id = k.id
JOIN pozycje_zamowien pz ON pz.zamowienie_id = z.id
GROUP BY k.id, k.imie, k.nazwisko ORDER BY suma_zamowien DESC, k.id LIMIT 5;

SELECT k.nazwa AS kategoria, COUNT(p.id) AS liczba_produktow
FROM kategorie k JOIN produkty p ON p.kategoria_id = k.id
GROUP BY k.id, k.nazwa HAVING COUNT(p.id) > 5
ORDER BY liczba_produktow DESC, k.nazwa, k.id;

SELECT p.id, p.nazwa
FROM produkty p LEFT JOIN pozycje_zamowien pz ON pz.produkt_id = p.id
WHERE pz.id IS NULL ORDER BY p.id;

SELECT status, COUNT(*) AS liczba_zamowien
FROM zamowienia GROUP BY status ORDER BY status;

SELECT pr.id, pr.imie, pr.nazwisko, COUNT(z.id) AS liczba_zamowien
FROM pracownicy pr LEFT JOIN zamowienia z ON z.pracownik_id = pr.id
GROUP BY pr.id, pr.imie, pr.nazwisko ORDER BY liczba_zamowien DESC, pr.id LIMIT 1;

SELECT k.id, k.imie, k.nazwisko, COUNT(z.id) AS liczba_zamowien
FROM klienci k LEFT JOIN zamowienia z ON z.klient_id = k.id
GROUP BY k.id, k.imie, k.nazwisko ORDER BY k.id;

SELECT k.nazwa AS kategoria, SUM(pz.ilosc * pz.cena_jednostkowa) AS wartosc_sprzedazy
FROM pozycje_zamowien pz
JOIN produkty p ON p.id = pz.produkt_id
JOIN kategorie k ON k.id = p.kategoria_id
GROUP BY k.id, k.nazwa ORDER BY wartosc_sprzedazy DESC, k.id LIMIT 5;

SELECT p.nazwa, k.nazwa AS kategoria, p.cena, ROUND(s.srednia_cena, 2) AS srednia_cena
FROM produkty p
JOIN kategorie k ON k.id = p.kategoria_id
JOIN (
    SELECT kategoria_id, AVG(cena) AS srednia_cena
    FROM produkty GROUP BY kategoria_id
) s ON s.kategoria_id = p.kategoria_id
WHERE p.cena > s.srednia_cena ORDER BY k.nazwa, p.cena DESC, p.id;

SELECT k.id, k.imie, k.nazwisko
FROM klienci k LEFT JOIN zamowienia z ON z.klient_id = k.id
WHERE z.id IS NULL ORDER BY k.id;

SELECT k.nazwa AS kategoria, COALESCE(SUM(pz.ilosc), 0) AS sprzedane_sztuki
FROM kategorie k
LEFT JOIN produkty p ON p.kategoria_id = k.id
LEFT JOIN pozycje_zamowien pz ON pz.produkt_id = p.id
GROUP BY k.id, k.nazwa ORDER BY sprzedane_sztuki DESC, k.nazwa, k.id;

SELECT pr.id, pr.imie, pr.nazwisko, COUNT(z.id) AS liczba_zamowien
FROM pracownicy pr LEFT JOIN zamowienia z ON z.pracownik_id = pr.id
GROUP BY pr.id, pr.imie, pr.nazwisko
HAVING COUNT(z.id) < (
    SELECT AVG(liczba_zamowien)
    FROM (
        SELECT COUNT(z2.id) AS liczba_zamowien
        FROM pracownicy pr2 LEFT JOIN zamowienia z2 ON z2.pracownik_id = pr2.id
        GROUP BY pr2.id
    ) liczby
)
ORDER BY liczba_zamowien, pr.id;

SELECT p.id, p.nazwa, COUNT(*) AS liczba_wystapien
FROM produkty p JOIN pozycje_zamowien pz ON pz.produkt_id = p.id
GROUP BY p.id, p.nazwa ORDER BY liczba_wystapien DESC, p.id LIMIT 3;
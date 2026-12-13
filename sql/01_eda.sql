/* =====================================================
   Uppgift 1 - Grundläggande EDA (explorativ dataanalys)
   Alla frågor går mot den städade tabellen refined.ansokningar
   (skapas i 00_ingest.sql). En rad = en ansökan (unikt diarienummer).
   ===================================================== */


-- a) Antal ansökningar per utbildningsområde, flest först
-- GROUP BY delar upp raderna i en grupp per utbildningsområde,
-- COUNT(*) räknar antalet rader (= ansökningar) i varje grupp
-- och ORDER BY ... DESC sorterar så att flest ansökningar hamnar överst.
SELECT
    utbildningsomrade,
    COUNT(*) AS antal_ansokningar
FROM refined.ansokningar
GROUP BY utbildningsomrade
ORDER BY antal_ansokningar DESC;

-- Resultat: Ekonomi (239), Teknik och tillverkning (221) och Data/IT (220) har flest ansökningar.



-- b) Antal BEVILJADE ansökningar per utbildningsområde
-- WHERE filtrerar bort alla rader som inte är beviljade INNAN grupperingen görs,
-- så COUNT(*) räknar bara beviljade ansökningar per område.
SELECT
    utbildningsomrade,
    COUNT(*) AS antal_beviljade
FROM refined.ansokningar
WHERE beslut = 'Beviljad'
GROUP BY utbildningsomrade
ORDER BY antal_beviljade DESC;

-- Resultat: Teknik och tillverkning (117) har flest beviljade. Data/IT får bara 31.



-- c) Antal AVSLAGNA ansökningar per utbildningsområde
-- Samma fråga som b), men filtret väljer ut avslagna ansökningar i stället.
SELECT
    utbildningsomrade,
    COUNT(*) AS antal_avslagna
FROM refined.ansokningar
WHERE beslut = 'Avslag'
GROUP BY utbildningsomrade
ORDER BY antal_avslagna DESC;

-- Resultat: Data/IT har flest avslag av alla områden (189 av 220, ca 86 %).



-- d) Antal BEVILJADE ansökningar per utbildningsnamn inom Data/IT
-- Två villkor kombineras med AND: ansökan ska vara beviljad OCH tillhöra Data/IT.
-- Vi sorterar först på antal och sedan alfabetiskt på namn när antalet är lika.
SELECT
    utbildningsnamn,
    COUNT(*) AS antal_beviljade
FROM refined.ansokningar
WHERE beslut = 'Beviljad'
  AND utbildningsomrade = 'Data/IT'
GROUP BY utbildningsnamn
ORDER BY antal_beviljade DESC, utbildningsnamn;

-- Resultat: 31 beviljade fördelade på 30 namn. Bara Technical Operations Specialist har 2.
-- Notera: "IT-Säkerhetsspecialist" och "IT-säkerhetsspecialist" räknas som olika namn
-- eftersom textjämförelsen skiljer på stora och små bokstäver.



-- e) Antal AVSLAGNA ansökningar per utbildningsnamn inom Data/IT
-- Samma upplägg som d), men för avslagna ansökningar.
SELECT
    utbildningsnamn,
    COUNT(*) AS antal_avslagna
FROM refined.ansokningar
WHERE beslut = 'Avslag'
  AND utbildningsomrade = 'Data/IT'
GROUP BY utbildningsnamn
ORDER BY antal_avslagna DESC, utbildningsnamn;

-- Resultat: Fullstack Developer (6), Pythonutvecklare inriktning AI (5) och Webbutvecklare inom .NET (5) toppar.
-- "Data Engineer" (4) och "Data engineer" (4) är samma utbildning, alltså egentligen 8 avslag.



-- f) Antal BEVILJADE ansökningar per utbildningsanordnare (administrativ enhet) och utbildningsnamn, inom Data/IT
-- GROUP BY på två kolumner ger en grupp per unik kombination av anordnare och utbildningsnamn.
SELECT
    anordnare,
    utbildningsnamn,
    COUNT(*) AS antal_beviljade
FROM refined.ansokningar
WHERE beslut = 'Beviljad'
  AND utbildningsomrade = 'Data/IT'
GROUP BY anordnare, utbildningsnamn
ORDER BY antal_beviljade DESC, anordnare, utbildningsnamn;

-- Resultat: alla kombinationer har 1 beviljad ansökan.
-- Nackademin förekommer 7 gånger och har alltså flest beviljade Data/IT-utbildningar.



-- g) Topp 5 län efter antal beviljade ansökningar
-- Utbildningar som ges i flera kommuner har värdet 'Flera kommuner' i kolumnen lan.
-- Det är inget riktigt län, så det filtreras bort med <> (inte lika med).
-- LIMIT 5 returnerar bara de fem första raderna efter sorteringen.
SELECT
    lan,
    COUNT(*) AS antal_beviljade
FROM refined.ansokningar
WHERE beslut = 'Beviljad'
  AND lan <> 'Flera kommuner'
GROUP BY lan
ORDER BY antal_beviljade DESC
LIMIT 5;

-- Resultat: Stockholm (89), Västra Götaland (89), Skåne (45), Jönköping (19), Östergötland (18).



-- h) Andel distans och andel bundna utbildningar inom respektive utbildningsområde
-- COUNT(*) FILTER (WHERE ...) räknar bara de rader i gruppen som uppfyller villkoret.
-- Andelen = delmängd / totalt * 100. Vi skriver 100.0 så att det blir decimaldivision,
-- och ROUND(..., 1) avrundar till en decimal.
SELECT
    utbildningsomrade,
    COUNT(*) AS totalt,
    ROUND(100.0 * COUNT(*) FILTER (WHERE studieform = 'Distans') / COUNT(*), 1) AS andel_distans_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE studieform = 'Bunden')  / COUNT(*), 1) AS andel_bunden_pct
FROM refined.ansokningar
GROUP BY utbildningsomrade
ORDER BY andel_distans_pct DESC;

-- Resultat: Data/IT är till 75,5 % platsbundet, bara 24,5 % av ansökningarna är på distans.



-- i) Antal utbildningar som innehåller ordet AI
-- regexp_matches söker efter ett mönster i texten. \b betyder ordgräns,
-- så '\bAI\b' matchar bara AI som eget ord (t.ex. "AI-utvecklare"),
-- men inte bokstäverna "ai" inuti andra ord som "Supply Chain" eller "Sustainability".
SELECT COUNT(*) AS antal_ai_ansokningar
FROM refined.ansokningar
WHERE regexp_matches(utbildningsnamn, '\bAI\b');

-- Resultat: 48 ansökningar innehåller ordet AI. Bara 2 av dem blev beviljade.



-- a) Antal ansökningar per utbildningsområde, flest först

SELECT
    utbildningsomrade,
    COUNT(*) AS antal_ansokningar
FROM refined.ansokningar
GROUP BY utbildningsomrade
ORDER BY antal_ansokningar DESC;

-- Resultat: Ekonomi (239), Teknik (221) and Data/IT (220) receive the most applications



-- b) Antal BEVILJADE ansökningar per utbildningsområde

SELECT
    utbildningsomrade,
    COUNT(*) AS antal_beviljade
FROM refined.ansokningar
WHERE beslut = 'Beviljad'
GROUP BY utbildningsomrade
ORDER BY antal_beviljade DESC;



-- c) Antal AVSLAGNA ansökningar per utbildningsområde
SELECT
    utbildningsomrade,
    COUNT(*) AS antal_avslagna
FROM refined.ansokningar
WHERE beslut = 'Avslag'
GROUP BY utbildningsomrade
ORDER BY antal_avslagna DESC;


--d) Antal BEVILJADE ansökningar per utbildningsnamn inom Data/IT
SELECT
    utbildningsnamn,
    COUNT(*) AS antal_beviljade
FROM refined.ansokningar
WHERE beslut = 'Beviljad'
  AND utbildningsomrade = 'Data/IT'
GROUP BY utbildningsnamn
ORDER BY antal_beviljade DESC, utbildningsnamn;


--e) Antal AVSLAGNA ansökningar per utbildningsnamn inom Data/IT
SELECT
    utbildningsnamn,
    COUNT(*) AS antal_avslagna
FROM refined.ansokningar
WHERE beslut = 'Avslag'
  AND utbildningsomrade = 'Data/IT'
GROUP BY utbildningsnamn
ORDER BY antal_avslagna DESC, utbildningsnamn;


--f) Antal BEVILJADE ansökningar per utbildningsanordnare (administrativ enhet) och utbildningsnamn, inom Data/IT
SELECT
    anordnare,
    utbildningsnamn,
    COUNT(*) AS antal_beviljade
FROM refined.ansokningar
WHERE beslut = 'Beviljad'
  AND utbildningsomrade = 'Data/IT'
GROUP BY anordnare, utbildningsnamn
ORDER BY antal_beviljade DESC, anordnare, utbildningsnamn;



--g) Topp 5 län efter antal beviljade ansökningar
SELECT
    lan,
    COUNT(*) AS antal_beviljade
FROM refined.ansokningar
WHERE beslut = 'Beviljad'
  AND lan <> 'Flera kommuner'
GROUP BY lan
ORDER BY antal_beviljade DESC
LIMIT 5;


-- h) Andel distans och andel bundna utbildningar inom respektive utbildningsområde

SELECT
    utbildningsomrade,
    COUNT(*) AS totalt,
    ROUND(100.0 * COUNT(*) FILTER (WHERE studieform = 'Distans') / COUNT(*), 1) AS andel_distans_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE studieform = 'Bunden')  / COUNT(*), 1) AS andel_bunden_pct
FROM refined.ansokningar
GROUP BY utbildningsomrade
ORDER BY andel_distans_pct DESC;


--i) Antal utbildningar som innehåller ordet AI
SELECT COUNT(*) AS antal_ai_ansokningar
FROM refined.ansokningar
WHERE regexp_matches(utbildningsnamn, '\bAI\b');

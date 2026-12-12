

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

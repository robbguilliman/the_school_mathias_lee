-- Fråga 2a (windows function): Vilka anordnare dominerar Data/IT, och hur stor del av de beviljade platserna har de?

--Varför intressant för The Skool: Antal beviljade ansökningar säger inte allt, eftersom en 
-- utbildning kan ha 35 eller 105 platser. Genom att rangordna konkurrenterna efter beviljade platser och 
-- visa deras andel av marknaden ser The Skool vilka som dominerar, och hur koncentrerad marknaden är

WITH per_anordnare AS (
    SELECT
        anordnare,
        COUNT(*)                                   AS antal_ansokningar,
        COUNT(*) FILTER (WHERE beslut = 'Beviljad') AS antal_beviljade,
        SUM(beviljade_platser)                     AS beviljade_platser
    FROM refined.ansokningar
    WHERE utbildningsomrade = 'Data/IT'
    GROUP BY anordnare
)
SELECT
    anordnare,
    antal_ansokningar,
    antal_beviljade,
    beviljade_platser,
    RANK() OVER (ORDER BY beviljade_platser DESC) AS rank_platser,
    ROUND(100.0 * beviljade_platser / SUM(beviljade_platser) OVER (), 1) AS andel_av_platser_pct,
    ROUND(100.0 * SUM(beviljade_platser) OVER (
              ORDER BY beviljade_platser DESC
              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
          / SUM(beviljade_platser) OVER (), 1) AS kumulativ_andel_pct
FROM per_anordnare
WHERE beviljade_platser > 0
ORDER BY rank_platser
LIMIT 10;

-- Insikt: Nackademin har ensam 22 % av alla beviljade Data/IT-platser. Topp 5 har över hälften. 
-- IT-Högskolan Sverige sökte 13 gånger men fick bara 2 beviljade, så många ansökningar garanterar inget.




-- Fråga 2a (windows function): Vilka anordnare dominerar Data/IT, och hur stor del av de beviljade platserna har de?

--Varför intressant för The Skool: Antal beviljade ansökningar säger inte allt, eftersom en 
-- utbildning kan ha 35 eller 105 platser. Genom att rangordna konkurrenterna efter beviljade platser och 
-- visa deras andel av marknaden ser The Skool vilka som dominerar, och hur koncentrerad marknaden är

SELECT
    anordnare,
    SUM(beviljade_platser) AS beviljade_platser,
    RANK() OVER (ORDER BY SUM(beviljade_platser) DESC) AS rank_platser,
    ROUND(100.0 * SUM(beviljade_platser) / SUM(SUM(beviljade_platser)) OVER (), 1) AS andel_pct
FROM refined.ansokningar
WHERE utbildningsomrade = 'Data/IT'
  AND beslut = 'Beviljad'
GROUP BY anordnare
ORDER BY rank_platser, anordnare
LIMIT 10;

-- Insikt: Nackademin har ensam 22 % av alla beviljade Data/IT-platser. Topp 5 har över hälften. 
-- IT-Högskolan Sverige sökte 13 gånger men fick bara 2 beviljade, så många ansökningar garanterar inget.



--Fråga 2b (set operation): Vilka Data/IT-utbildningar har både beviljats och avslagits, och vilka har bara beviljats?

--Varför intressant för The Skool: Om samma utbildningsnamn beviljas för en anordnare men avslås för en annan är det inte namnet 
-- eller yrket som avgör. Då avgör ansökans kvalitet, till exempel arbetslivsförankringen. Utbildningar som bara beviljats och 
-- aldrig avslagits är "säkra kort", där MYH ser ett tydligt behov.


-- INTERSECT: namn som finns i BÅDA mängderna
SELECT lower(utbildningsnamn) AS utbildningsnamn
FROM refined.ansokningar
WHERE utbildningsomrade = 'Data/IT' AND beslut = 'Beviljad'
INTERSECT
SELECT lower(utbildningsnamn)
FROM refined.ansokningar
WHERE utbildningsomrade = 'Data/IT' AND beslut = 'Avslag'
ORDER BY utbildningsnamn;

-- EXCEPT: namn som beviljats men ALDRIG avslagits
SELECT lower(utbildningsnamn) AS utbildningsnamn
FROM refined.ansokningar
WHERE utbildningsomrade = 'Data/IT' AND beslut = 'Beviljad'
EXCEPT
SELECT lower(utbildningsnamn)
FROM refined.ansokningar
WHERE utbildningsomrade = 'Data/IT' AND beslut = 'Avslag'
ORDER BY utbildningsnamn;

-- Insikt: Säkerhet, test/QA, Java och .NET förekommer i båda listorna. Behovet finns, men ansökans kvalitet avgör. Spel, 
-- inbyggda system/IoT, DBA och DevSecOps beviljades utan att något avslag registrerades. 




-- Fråga 2c (regex): Vilken teknisk inriktning inom Data/IT har högst beviljandegrad?

-- Varför intressant för The Skool: Utbildningsnamnen är fritext på svenska och engelska, och området Data/IT är för brett
--  för att planera utifrån. Genom att klassificera namnen med regex i inriktningar som säkerhet, AI/data och utveckling ser The Skool vilken nisch de har störst chans att få beviljad.


WITH kategoriserad AS (
    SELECT
        *,
        CASE
            WHEN regexp_matches(utbildningsnamn, '(?i)(säkerhet|security|cyber|soc-|sårbar|iam|forensik)')
                THEN 'Säkerhet'
            WHEN regexp_matches(utbildningsnamn, '(?i)(\bAI\b|maskininlärning|machine learning|data scien|data engineer|analy|\bBI\b|business intelligence|data management|data &)')
                THEN 'AI/Data'
            WHEN regexp_matches(utbildningsnamn, '(?i)(moln|cloud|infrastru|nätverk|network|devops|techops|operations)')
                THEN 'Moln/Infra/Ops'
            WHEN regexp_matches(utbildningsnamn, '(?i)(test|\bQA\b)')
                THEN 'Test/QA'
            WHEN regexp_matches(utbildningsnamn, '(?i)(\bUX|design)')
                THEN 'UX/Design'
            WHEN regexp_matches(utbildningsnamn, '(?i)(utveckl|developer|programmer|engineer|\.net|java|python|fullstack|frontend|backend|embedded|iot)')
                THEN 'Mjukvaruutveckling'
            ELSE 'Övrigt'
        END AS inriktning
    FROM refined.ansokningar
    WHERE utbildningsomrade = 'Data/IT'
)
SELECT
    inriktning,
    COUNT(*)                                    AS antal_ansokningar,
    COUNT(*) FILTER (WHERE beslut = 'Beviljad') AS antal_beviljade,
    ROUND(100.0 * antal_beviljade / antal_ansokningar, 1) AS beviljandegrad_pct,
    SUM(beviljade_platser)                      AS beviljade_platser
FROM kategoriserad
GROUP BY inriktning
ORDER BY beviljandegrad_pct DESC;

-- Insikt: Säkerhet är den klart bästa nischen. Den har näst högst beviljandegrad och flest beviljade platser (826, ca 35 % av alla Data/IT-platser). 
-- AI/Data har 53 ansökningar men bara 7,5 % beviljade. Rekommendation till The Skool: sök inom cybersäkerhet eller test/QA, inte AI eller generell utveckling.
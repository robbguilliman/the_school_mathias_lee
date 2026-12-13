/* =====================================================
   Uppgift 2 - Datadrivna beslut
   Tre egna frågor, en per teknik:
   2a window function, 2b set operation, 2c regex
   ===================================================== */


-- Fråga 2a (window function): Vilka anordnare dominerar Data/IT, och hur stor del av de beviljade platserna har de?

-- Varför intressant för The Skool: Antal beviljade ansökningar säger inte allt, eftersom en
-- utbildning kan ha 35 eller 105 platser. Genom att rangordna konkurrenterna efter beviljade platser och
-- visa deras andel av marknaden ser The Skool vilka som dominerar, och hur koncentrerad marknaden är.

-- Steg 1 (CTE): räkna ansökningar, beviljade och beviljade platser per anordnare inom Data/IT.
--   COUNT(*) FILTER (...) räknar bara beviljade. Avslagna ansökningar har 0 beviljade platser.
-- Steg 2 (window functions): på resultatet från steg 1
--   RANK() OVER (ORDER BY ...) ger placering (lika värden får samma rank, nästa hoppas över),
--   SUM(...) OVER () ger totalsumman över ALLA rader utan att slå ihop dem,
--   så varje anordnares platser kan delas med totalen -> marknadsandel i %.
WITH per_anordnare AS (
    SELECT
        anordnare,
        COUNT(*)                                    AS antal_ansokningar,
        COUNT(*) FILTER (WHERE beslut = 'Beviljad') AS antal_beviljade,
        SUM(beviljade_platser)                      AS beviljade_platser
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
    ROUND(100.0 * beviljade_platser / SUM(beviljade_platser) OVER (), 1) AS andel_pct
FROM per_anordnare
ORDER BY rank_platser, anordnare
LIMIT 10;

-- Insikt: Nackademin har ensam 22 % av alla 2 363 beviljade Data/IT-platser. Topp 5 har tillsammans över hälften (ca 53 %).
-- IT-Högskolan Sverige sökte 13 gånger men fick bara 2 beviljade, så många ansökningar garanterar inget.



-- Fråga 2b (set operation): Vilka Data/IT-utbildningar har både beviljats och avslagits, och vilka har bara beviljats?

-- Varför intressant för The Skool: Om samma utbildningsnamn beviljas för en anordnare men avslås för en annan är det inte namnet
-- eller yrket som avgör. Då avgör ansökans kvalitet, till exempel arbetslivsförankringen. Utbildningar som bara beviljats och
-- aldrig avslagits är "säkra kort", där MYH ser ett tydligt behov.

-- Två SELECT-satser ger två mängder av utbildningsnamn: beviljade och avslagna.
-- lower() gör om till gemener så att t.ex. "UX-designer" och "UX-Designer" räknas som samma namn.
-- Set operations jämför hela rader och tar bort dubbletter.

-- INTERSECT: namn som finns i BÅDA mängderna
SELECT lower(utbildningsnamn) AS utbildningsnamn
FROM refined.ansokningar
WHERE utbildningsomrade = 'Data/IT' AND beslut = 'Beviljad'
INTERSECT
SELECT lower(utbildningsnamn)
FROM refined.ansokningar
WHERE utbildningsomrade = 'Data/IT' AND beslut = 'Avslag'
ORDER BY utbildningsnamn;

-- EXCEPT: namn som finns i den första mängden (beviljade) men INTE i den andra (avslagna)
SELECT lower(utbildningsnamn) AS utbildningsnamn
FROM refined.ansokningar
WHERE utbildningsomrade = 'Data/IT' AND beslut = 'Beviljad'
EXCEPT
SELECT lower(utbildningsnamn)
FROM refined.ansokningar
WHERE utbildningsomrade = 'Data/IT' AND beslut = 'Avslag'
ORDER BY utbildningsnamn;

-- Insikt: 15 namn finns i båda listorna, t.ex. säkerhet, test/QA, Java och .NET. Behovet finns, men ansökans kvalitet avgör.
-- 13 namn beviljades utan något avslag, t.ex. spel, inbyggda system/IoT, DBA och DevSecOps.



-- Fråga 2c (regex): Vilken teknisk inriktning inom Data/IT har högst beviljandegrad?

-- Varför intressant för The Skool: Utbildningsnamnen är fritext på svenska och engelska, och området Data/IT är för brett
-- för att planera utifrån. Genom att klassificera namnen med regex i inriktningar som säkerhet, AI/data och utveckling
-- ser The Skool vilken nisch de har störst chans att få beviljad.

-- Steg 1 (CTE): ge varje Data/IT-ansökan en inriktning.
--   lower() gör namnet till gemener så att mönstren inte behöver skrivas i både stora och små bokstäver.
--   regexp_matches(text, mönster) är sant om mönstret finns någonstans i texten.
--   | betyder "eller", och \b är ordgräns (\bai\b matchar "ai-utvecklare" men inte "supply chain").
--   CASE WHEN testas uppifrån och ned och första träffen vinner. Därför hamnar
--   "IT-Säkerhetstestare" under Säkerhet och inte under Test/QA.
-- Steg 2: gruppera per inriktning och räkna ansökningar, beviljade och beviljandegrad i %.
WITH kategoriserad AS (
    SELECT
        *,
        CASE
            WHEN regexp_matches(lower(utbildningsnamn), 'säkerhet|security|cyber|soc-|sårbar|iam|forensik')
                THEN 'Säkerhet'
            WHEN regexp_matches(lower(utbildningsnamn), '\bai\b|maskininlärning|machine learning|data scien|data engineer|analy|\bbi\b|business intelligence|data management|data &')
                THEN 'AI/Data'
            WHEN regexp_matches(lower(utbildningsnamn), 'moln|cloud|infrastru|nätverk|network|devops|techops|operations')
                THEN 'Moln/Infra/Ops'
            WHEN regexp_matches(lower(utbildningsnamn), 'test|\bqa\b')
                THEN 'Test/QA'
            WHEN regexp_matches(lower(utbildningsnamn), '\bux|design')
                THEN 'UX/Design'
            WHEN regexp_matches(lower(utbildningsnamn), 'utveckl|developer|programmer|engineer|java|python|fullstack|frontend|backend|embedded|iot')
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

-- Insikt: Säkerhet är den klart bästa nischen. Den har näst högst beviljandegrad (25 %) och flest beviljade platser
-- (826, ca 35 % av alla Data/IT-platser). AI/Data har 53 ansökningar men bara 7,5 % beviljade.
-- Rekommendation till The Skool: sök inom cybersäkerhet eller test/QA, inte AI eller generell utveckling.

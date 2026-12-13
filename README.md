# The Skool – analys av MYH:s ansökningsomgång 2025

## Syfte

För att få bedriva yrkeshögskoleutbildning med statliga medel måste en utbildningsanordnare ansöka hos Myndigheten för yrkeshögskolan (MYH). Det här projektet analyserar MYH:s beslut för ansökningsomgång 2025 med SQL i DuckDB. Målet är att hjälpa utbildningsanordnaren **The Skool** att fatta datadrivna beslut om vilka program de ska söka, och var.

**Data:** [Resultat för program, ansökningsomgång 2025](https://www.myh.se/yrkeshogskolan/resultat-ansokningsomgangar/resultat-for-program), Tabell 3. Tabellen har 1 184 ansökningar med en rad per ansökan (diarienummer).

## Projektstruktur

```
the_school_mathias_lee/
├── data/
│   └── resultat-ansokningsomgang-2025.xlsx   # rådata från MYH
├── sql/
│   ├── 00_ingest.sql                # läser in Tabell 3 med read_xlsx → staging → refined
│   ├── 01_eda.sql                   # Uppgift 1: grundläggande EDA (a–i)
│   └── 02_datadrivna_beslut.sql     # Uppgift 2: window function, set operation, regex
├── .gitignore
└── README.md
```

## Så kör du projektet

Kräver [DuckDB](https://duckdb.org/docs/installation/). Kör kommandona från repots rotmapp:

```bash
duckdb data/the_skool.duckdb < sql/00_ingest.sql
duckdb -ui data/the_skool.duckdb
```

Det första kommandot skapar databasen och läser in datan. Det andra öppnar DuckDB UI i webbläsaren, där skripten `01_eda.sql` och `02_datadrivna_beslut.sql` kan köras. Databasfilen (`*.duckdb`) ignoreras av git, eftersom den alltid kan byggas om från Excel-filen.

## Datainläsning (`00_ingest.sql`)

Excel-filen har sex rader rubriktext innan kolumnnamnen. Därför används `range = 'A7:AB1191'` i `read_xlsx()` så att rad 7 blir header. Datan sparas i två schemas:

- **`staging.ansokningar`** – rådata exakt som i Excel.
- **`refined.ansokningar`** – städad data: kolumnnamn i snake_case utan å/ä/ö och mellanslag, `trim()` på textkolumner och heltal i stället för decimaltal.

<!-- SCREENSHOT 1: DuckDB UI med resultatet av `DESC refined.ansokningar;` eller `SELECT * FROM refined.ansokningar LIMIT 10;` -->
![Den städade tabellen refined.ansokningar](assets/01_refined_tabell.png)

*Den städade tabellen `refined.ansokningar` i DuckDB UI. Kolumnnamnen är omdöpta till snake_case och textvärdena är trimmade. Alla analyser i projektet går mot den här tabellen.*

## Uppgift 1 – Grundläggande EDA (`01_eda.sql`)

| Fråga | Vad den visar | Teknik |
|---|---|---|
| a | Antal ansökningar per utbildningsområde | `GROUP BY`, `COUNT(*)`, `ORDER BY` |
| b–c | Beviljade respektive avslagna per område | `WHERE` + `GROUP BY` |
| d–e | Beviljade respektive avslagna per utbildningsnamn inom Data/IT | `WHERE ... AND ...` |
| f | Beviljade per anordnare och utbildningsnamn inom Data/IT | `GROUP BY` på två kolumner |
| g | Topp 5 län efter beviljade ansökningar | `<>`, `LIMIT` |
| h | Andel distans och bunden per område | `COUNT(*) FILTER (WHERE ...)`, `ROUND` |
| i | Antal utbildningar med ordet AI | `regexp_matches` med ordgräns `\b` |

<!-- SCREENSHOT 2: resultatet av fråga 1a (ansökningar per utbildningsområde) -->
![Ansökningar per utbildningsområde](assets/02_ansokningar_per_omrade.png)

*Fråga 1a. Ekonomi (239), Teknik och tillverkning (221) och Data/IT (220) är de områden som får flest ansökningar. Data/IT är alltså ett av de mest eftersökta områdena att starta utbildningar inom.*

<!-- SCREENSHOT 3: resultatet av fråga 1c (avslagna per utbildningsområde) -->
![Avslagna ansökningar per utbildningsområde](assets/03_avslag_per_omrade.png)

*Fråga 1c. Data/IT har flest avslag av alla områden: 189 av 220 ansökningar, cirka 86 %. Det är den viktigaste insikten för The Skool. Konkurrensen inom IT är hård och de flesta ansökningar avslås.*

<!-- SCREENSHOT 4: resultatet av fråga 1g (topp 5 län) -->
![Topp 5 län](assets/04_topp5_lan.png)

*Fråga 1g. Stockholm och Västra Götaland delar förstaplatsen med 89 beviljade ansökningar var. Ansökningar som gäller flera kommuner har filtrerats bort, eftersom "Flera kommuner" inte är ett län.*

<!-- SCREENSHOT 5: resultatet av fråga 1h (andel distans/bunden) -->
![Andel distans och bunden per område](assets/05_distans_bunden.png)

*Fråga 1h. Data/IT är till 75,5 % platsbundet. Bara en fjärdedel av IT-ansökningarna gäller distansutbildning, så distans är ett mindre konkurrensutsatt segment inom IT.*

<!-- SCREENSHOT 6: resultatet av fråga 1i (antal AI-utbildningar) -->
![Utbildningar med ordet AI](assets/06_ai_utbildningar.png)

*Fråga 1i. 48 ansökningar innehåller ordet AI. Regex med ordgränsen `\b` används så att bokstäverna "ai" inuti ord som "Supply Chain" inte räknas. Bara 2 av de 48 ansökningarna blev beviljade.*

## Uppgift 2 – Datadrivna beslut (`02_datadrivna_beslut.sql`)

### 2a – Window function: vilka anordnare dominerar Data/IT?

En CTE räknar ansökningar, beviljade och beviljade platser per anordnare. Sedan ger `RANK() OVER` varje anordnare en placering och `SUM() OVER ()` räknar ut marknadsandelen av alla beviljade platser. Platser är ett bättre mått än antal ansökningar, eftersom en utbildning kan ha 35 eller 105 platser.

<!-- SCREENSHOT 7: resultatet av fråga 2a -->
![Marknadsandelar inom Data/IT](assets/07_window_marknadsandel.png)

*Nackademin har ensam 22 % av alla 2 363 beviljade Data/IT-platser, och topp 5 har tillsammans över hälften. IT-Högskolan Sverige sökte 13 gånger men fick bara 2 beviljade, så många ansökningar garanterar inget.*

### 2b – Set operation: vilka utbildningar beviljas och avslås?

`INTERSECT` ger de utbildningsnamn som både beviljats och avslagits. `EXCEPT` ger de som beviljats men aldrig avslagits. `lower()` gör att namn som bara skiljer sig i stora och små bokstäver räknas som samma.

<!-- SCREENSHOT 8: resultatet av INTERSECT och EXCEPT, gärna sida vid sida -->
![INTERSECT och EXCEPT](assets/08_set_operations.png)

*15 utbildningsnamn finns i båda listorna, t.ex. säkerhet, test/QA, Java och .NET. Där avgör ansökans kvalitet, inte yrket. 13 namn beviljades utan något avslag, t.ex. spel, inbyggda system/IoT, DBA och DevSecOps. De är "säkra kort" där MYH ser ett tydligt behov.*

### 2c – Regex: vilken inriktning inom Data/IT har högst beviljandegrad?

Utbildningsnamnen är fritext. `regexp_matches` i en `CASE WHEN` delar in dem i inriktningar som säkerhet, AI/data och moln. Sedan räknas beviljandegraden per inriktning.

<!-- SCREENSHOT 9: resultatet av fråga 2c -->
![Beviljandegrad per inriktning](assets/09_regex_inriktning.png)

*Säkerhet har näst högst beviljandegrad (25 %) och flest beviljade platser (826, ca 35 % av alla Data/IT-platser). AI/Data har 53 ansökningar men bara 7,5 % beviljade.*

## Slutsatser och rekommendation till The Skool

1. **Data/IT är svårast att få beviljat.** Området har lägst beviljandegrad av alla, och 86 % av ansökningarna avslogs.
2. **Marknaden är koncentrerad.** Nackademin har 22 % av de beviljade IT-platserna.
3. **AI är en trend men beviljas sällan.** 48 ansökningar ledde till 2 beviljade.
4. **Säkerhet och test/QA är de bästa nischerna** inom IT. De har högst beviljandegrad, och säkerhet ger flest platser.
5. **Distans är ett mindre konkurrensutsatt segment.** IT-utbildningar är till 75 % platsbundna.

**Rekommendation:** The Skool bör söka en utbildning inom cybersäkerhet eller test/QA, gärna på distans, och lägga stor vikt vid arbetslivsförankringen i ansökan.

## Presentation och video

- Presentation: [`presentation/the_skool_presentation.pdf`](presentation/the_skool_presentation.pdf)
- Video: https://drive.google.com/file/d/1vPgJLdDXRTkJgRxAV_gGvk-__R2odA2S/view?usp=sharing

## LLM-användning

En LLM har använts som bollplank och stöd vid formulering av README och presentation. All kod har körts och granskats.

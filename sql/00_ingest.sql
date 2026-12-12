-- load the excel extension so DuckDB can read .xlsx files
INSTALL excel;
LOAD excel;

-- staging = raw data, refined = cleaned data
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS refined;

-- raw data exactly as in Excel
-- headers are on row 7, so the range starts at A7
CREATE OR REPLACE TABLE staging.ansokningar AS (
    SELECT *
    FROM read_xlsx('data/resultat-ansokningsomgang-2025.xlsx',
                   sheet = 'Tabell 3',
                   range = 'A7:AB1191')
);

-- cleaned table:
-- snake_case column names without å/ä/ö and spaces,
-- trim() on text columns (e.g. " Integrerad Helikopterpilotutbildning" has a leading space),
-- integers instead of doubles
CREATE OR REPLACE TABLE refined.ansokningar AS (
    SELECT
        trim("Utbildningsområde")                        AS utbildningsomrade,
        trim("Utbildningsnamn")                          AS utbildningsnamn,
        trim("Beslut")                                   AS beslut,
        trim("Diarienummer")                             AS diarienummer,
        "Flera kommuner"                                 AS flera_kommuner,
        "Antal kommuner"::INTEGER                        AS antal_kommuner,
        trim("Län")                                      AS lan,
        trim("Kommun")                                   AS kommun,
        "YH-poäng"::INTEGER                              AS yh_poang,
        "Studieform"                                     AS studieform,
        trim("Utbildningsanordnare administrativ enhet") AS anordnare,
        "Huvudmannatyp"                                  AS huvudmannatyp,
        "Sökta platser totalt"::INTEGER                  AS sokta_platser,
        "Beviljade platser totalt"::INTEGER              AS beviljade_platser
    FROM staging.ansokningar
);
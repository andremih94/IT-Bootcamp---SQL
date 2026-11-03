-- 1. У part_d.sql направите и напуните табеле
CREATE OR REPLACE TABLE dim_team AS 
SELECT team_id, team_name
FROM teams;

SELECT * FROM dim_team;

CREATE OR REPLACE TABLE dim_player AS 
SELECT player_id, 
        first_name AS ime, 
        last_name AS prezime, 
        position AS pozicija,
        nationality AS nacionalnost
FROM players
UNION ALL 
SELECT -1, 'Nepoznato', 'Nepoznato', 'Nepoznato', 'Nepoznato';

SELECT * FROM dim_player WHERE player_id = -1;

CREATE OR REPLACE TABLE dim_referee AS 
SELECT referee_id,
       referee_name,
       nationality
FROM referees;
SELECT * FROM dim_referee;

CREATE OR REPLACE TABLE fact_card AS
SELECT e.event_id,
       e.match_id,
       CAST(DATE_FORMAT(m.kickoff_ts, 'yyyyMMdd') AS INT) AS date_key,
       e.team_id,
       COALESCE(p.player_id, -1) AS player_id,
       m.referee_id,
       e.event_type AS card_type
FROM match_events e
JOIN matches m ON e.match_id = m.match_id
LEFT JOIN players p ON e.player_id = p.player_id
WHERE e.event_type IN ('yellow_card', 'second_yellow', 'red_card');

SELECT * FROM fact_card;
-- 2. Упитом покажите да fact_card има исто редова колико има картонских догађаја
SELECT 
        (SELECT COUNT(*) FROM fact_card) AS broj_u_fact_card,
        (SELECT COUNT(*) FROM match_events WHERE event_type IN('yellow_card', 'second_yellow', 'red_card')) AS broj_kartona_u_events;
-- 3. Колико картона има player_id = -1?
SELECT COUNT(*) AS broj_nepoznatih
FROM fact_card
WHERE player_id = -1;
-- 4. У README.md, у пар реченица опишите модел: шта је један ред у fact_card, који су кључеви
-- (везе) и зашто мислите да картони имају своју табелу чињеница. -- README.md azuriran.
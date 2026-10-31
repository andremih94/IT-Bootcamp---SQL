-- Део В - прозорске функције
-- Свако питање мора да користи бар једну прозорску функцију.
-- 1. Колики удео у укупном броју голова лиге у сезони 2024/25 има сваки клуб? Ко има највећи
-- удео?
    WITH po_klubu AS (
        SELECT m.season, t.team_name, 
        SUM(CASE WHEN m.home_team_id = t.team_id THEN m.home_goals ELSE m.away_goals END) AS golovi
    FROM matches AS m
    JOIN teams AS t ON m.home_team_id = t.team_id OR m.away_team_id = t.team_id
    WHERE m.season = '2024/25'
    GROUP BY m.season, t.team_name
    ),
    ukupni_golovi AS (
        SELECT team_name, 
               golovi,
               SUM(golovi) OVER (PARTITION BY season) AS ukupno_golova_lige
        FROM po_klubu
    )
    SELECT team_name, 
           golovi,
           ukupno_golova_lige,
           ROUND(100 * golovi / ukupno_golova_lige, 2) AS udeo_pct
    FROM ukupni_golovi
    ORDER BY udeo_pct DESC;
   
-- 2. Која су три стадиона са највећом просечном посетом у сезони 2024/25?
    WITH stadioni AS (SELECT DISTINCT m.stadium_id, s.stadium_name,
         ROUND(AVG(m.attendance) OVER (PARTITION BY s.stadium_id), 0) AS prosek_stadiona
    FROM stadiums AS s
    JOIN matches AS m ON s.stadium_id = m.stadium_id
    WHERE m.season = '2024/25'
    ORDER BY prosek_stadiona DESC
    )
    SELECT stadium_id, stadium_name, prosek_stadiona
    FROM stadioni
    ORDER BY prosek_stadiona DESC
    LIMIT 3;
    
-- 3. За сваки клуб, ко је дао последњи гол клуба у сезони 2024/25 и када? Који клуб је последњи гол дао најраније?
      SELECT t.team_name, p.first_name, p.last_name, m.kickoff_ts, 
           ROW_NUMBER() OVER (PARTITION BY me.team_id ORDER BY m.kickoff_ts DESC) AS rn
    FROM match_events AS me
    JOIN players AS p ON me.player_id = p.player_id
    JOIN teams AS t ON me.team_id = t.team_id
    JOIN matches AS m ON me.match_id = m.match_id
    WHERE m.season = '2024/25' AND me.event_type IN('goal', 'penlaty_goal')
    QUALIFY rn = 1
    ORDER BY m.kickoff_ts ASC;

-- 4. За домаће утакмице клуба Northport United у сезони 2024/25 прикажите посету и промену у односу на претходну домаћу утакмицу. Где је највећи пад?
    WITH poseta AS (
            SELECT m.kickoff_ts,
            m.attendance
            FROM matches AS m
            JOIN teams AS t ON t.team_id = m.home_team_id
            WHERE m.season = '2024/25' AND t.team_name = 'Northport United'
    )
    SELECT kickoff_ts,
           attendance,
           LAG(attendance) OVER (ORDER BY kickoff_ts) AS prethodna_utakmica,
           attendance - LAG(attendance) OVER (ORDER BY kickoff_ts) AS promena
    FROM poseta
    ORDER BY promena ASC; -- Najveci pad je 10267 manje posetioca, utakmica 10. novembra 2024. Na prethodnoj od te je bila daleko veca posecenost - 49419 ljudi.

-- 5. Пратите бодове клуба Northport City утакмицу по утакмицу у сезони 2024/25. У којој утакмици по реду и ког датума је прешао 50 бодова?

WITH po_klubu AS (
     SELECT m.home_team_id AS team_id, m.kickoff_ts,
            CASE WHEN m.home_goals > m.away_goals THEN 3
                 WHEN m.home_goals = m.away_goals THEN 1
                 ELSE 0 END AS bodovi
    FROM matches AS m 
    WHERE m.season = '2024/25'
    UNION ALL
    SELECT m.away_team_id AS team_id, m.kickoff_ts,
           CASE WHEN m.away_goals > m.home_goals THEN 3
                WHEN m.away_goals = m.home_goals THEN 1
                ELSE 0 END AS bodovi
     FROM matches AS m
     WHERE m.season = '2024/25' 
   ),
   tekuci AS (
     SELECT p.team_id, p.kickoff_ts, p.bodovi,
            ROW_NUMBER() OVER (PARTITION BY p.team_id ORDER BY p.kickoff_ts) AS redni_br,
            SUM(p.bodovi) OVER (PARTITION BY p.team_id ORDER BY p.kickoff_ts ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS ukupno_bodova
    FROM po_klubu AS p
   )
   SELECT t.team_name, c.redni_br, c.kickoff_ts, c.ukupno_bodova
   FROM tekuci AS c
   JOIN teams AS t ON t.team_id = c.team_id
   WHERE t.team_name = 'Northport City'
   ORDER BY c.kickoff_ts; -- 21. utakmicom je presao u 50 + bodova. Ako se skine WHERE uslov c.ukupno_bodova >=50 lepo se otprate sve utakmice tako da se jasno vidi i prethodna utakmica i br bodova.
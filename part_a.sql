-- Део А - питања о подацима
-- 1. Колико утакмица је одиграно у фебруару 2025?
    SELECT COUNT(*) AS br_utakmica
    FROM matches
    WHERE kickoff_ts >= '2025-02-01' AND kickoff_ts < '2025-03-01'; -- 40 utakmica.

-- 2. Који стадион има највећи капацитет, а који је највећи стадион неког клуба?
    SELECT DISTINCT s.stadium_name, s.capacity
    FROM stadiums AS s
    JOIN matches AS m ON s.stadium_id = m.stadium_id
    JOIN teams AS t ON m.home_team_id = t.team_id
    ORDER BY capacity DESC
    LIMIT 1; -- National Stadium je najveci sa kapacitetom od 80000 ljudi. 

SELECT team_name, stadium_name, capacity
FROM teams AS t
JOIN stadiums AS s ON s.stadium_id = t.stadium_id
ORDER BY capacity DESC
LIMIT 1; -- Harbourside Park od Northport United-a sa kapacitetom od 52000 gledalaca je najveci stadion nekog tima.

-- 3. Колико играча у лиги има српско држављанство (nationality = 'Serbia')?
    SELECT DISTINCT player_id, first_name, last_name, nationality
    FROM players
    WHERE nationality = 'Serbia'; -- 42 igraca, moze da se uradi i sa COUNT(*) pa GROUP BY player_id, first_name, last_name.

-- 4. Колико утакмица је завршено резултатом 1:1?
    SELECT COUNT(*)
    FROM matches
    WHERE home_goals = 1 AND away_goals = 1; -- 94 utakmice sa tim rezultatom.

-- 5. Колика је просечна посета по сезони?
    SELECT season, ROUND(AVG(attendance), 0) AS prosecna_poseta
    FROM matches
    GROUP BY season; -- 2023/24 - 24253 i 2024/25 - 24199.

-- 6. Колико голова је дато из пенала по сезони?
    SELECT m.season, COUNT(*) AS br_golova
    FROM match_events AS me
    JOIN matches AS m ON me.match_id = m.match_id
    WHERE me.event_type IN('penalty_goal')
    GROUP BY season; -- 2023/24 104 i 2024/25 109.

-- 7. Колико различитих играча је дало бар један гол у сезони 2024/25?
    SELECT DISTINCT me.player_id
    FROM match_events AS me
    JOIN matches AS m ON m.match_id = me.match_id
    WHERE season = '2024/25' AND me.event_type ILIKE ('%goal%'); -- 330 takvih igraca.

-- 8. Који судија је највише пута судио утакмице клуба Northport United?
    SELECT r.referee_id, r.referee_name, COUNT(*) AS br_utakmica
    FROM referees AS r
    JOIN matches AS m ON r.referee_id = m.referee_id
    JOIN teams AS t ON m.home_team_id = t.team_id OR m.away_team_id = t.team_id
    WHERE t.team_name = 'Northport United'
    GROUP BY r.referee_id, r.referee_name
    ORDER BY br_utakmica DESC
    LIMIT 1; -- Peter Lindgren sa 9 utakmica.

-- 9. Који судија је у сезони 2024/25 имао највећи удео утакмица у којима је досуђен бар један пенал, дат или промашен?
    SELECT r.referee_id, 
           r.referee_name, 
           SUM(CASE WHEN m.home_team_id = me.team_id OR m.away_team_id = me.team_id AND me.event_type IN('penalty_miss', 'penalty_goal') THEN 1 ELSE 0 END) AS broj_penala,
           SUM(CASE WHEN m.home_team_id = me.team_id OR m.away_team_id = me.team_id AND me.event_type IN('penalty_miss', 'penalty_goal') THEN 1 ELSE 0 END) / COUNT(DISTINCT me.match_id) AS udeo
    FROM referees AS r
    JOIN matches AS m ON r.referee_id = m.referee_id
    JOIN match_events AS me ON me.match_id = m.match_id
    WHERE season = '2024/25'
    GROUP BY r.referee_id, r.referee_name
    ORDER BY udeo DESC
    LIMIT 1; -- Peter Lindgren sa udeom 9,3 takvih utakmica.

-- 10. Који тренер је освојио највише бодова у утакмицама у којима је његов тим губио на полувремену? Рачунајте и домаће и гостујуће утакмице.
    
   WITH poeni AS (
    SELECT home_team_id AS team_id,
        CASE WHEN home_goals > away_goals THEN 3
             WHEN home_goals = away_goals THEN 1
             ELSE 0 END AS bodovi
    FROM matches
    WHERE home_goals_ht < away_goals_ht
    UNION ALL 
    SELECT away_team_id,
        CASE WHEN away_goals > home_goals THEN 3
             WHEN away_goals = home_goals THen 1
             ELSE 0 END AS bodovi
    FROM matches
    WHERE away_goals_ht < home_goals_ht
   )
SELECT ms.manager_name, SUM(p.bodovi) AS ukupno_bodova
FROM poeni AS p
JOIN manager_spells AS ms ON ms.team_id = p.team_id
GROUP BY ms.manager_name
ORDER BY ukupno_bodova DESC
LIMIT 1; -- Zoran Tosic.
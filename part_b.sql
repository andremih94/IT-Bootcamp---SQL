-- Део Б - извештај о сезони 2024/25
-- Управа лиге тражи кратак извештај о сезони 2024/25. Предајете два фајла: извештај у формату по
-- избору (Markdown, Txt или PDF) и part_b.sql са свим упитима које сте користили. За сваки
-- одељак у извештају дајте малу табелу или неколико бројева, и реченицу или две шта ти бројеви
-- значе.
-- 1. Преглед сезоне: број утакмица и голова, просечан број голова по утакмици, удео победа
-- домаћина, нерешених и победа гостију.
    SELECT season, COUNT(match_id) AS br_meceva, 
           SUM(home_goals + away_goals) AS br_golova,
           ROUND(SUM(home_goals + away_goals) / COUNT(match_id), 2) AS prosecan_br_golova_po_u,
           ROUND(SUM(CASE WHEN home_goals > away_goals THEN 1 ELSE 0 END) / COUNT(match_id) * 100, 2) AS udeo_pobeda_domacina,
           ROUND(SUM(CASE WHEN away_goals > home_goals THEN 1 ELSE 0 END) / COUNT(match_id) * 100, 2) AS udeo_pobeda_gostiju,
           ROUND(SUM(CASE WHEN home_goals = away_goals THEN 1 ELSE 0 END) / COUNT(match_id) * 100, 2) AS udeo_neresenih
    FROM matches
    WHERE season = '2024/25'
    GROUP BY season;
-- 2. По месецима: број утакмица и голова по месецима, и просечан број голова по утакмици у
-- сваком месецу. Који месец се издваја?
    SELECT DATE_FORMAT(kickoff_ts, 'yyyy-MM') AS mesec,
           COUNT(*) AS br_utakmica,
           SUM(home_goals + away_goals) AS br_golova, 
           ROUND(SUM(home_goals + away_goals) / COUNT(*), 2) AS prosecan_br_golova_po_mesecu
    FROM matches
    WHERE season = '2024/25'
    GROUP BY mesec
    ORDER BY prosecan_br_golova_po_mesecu DESC; --Avgust 2024 ima najvisi prosek golova po utakmici, ali se ni jedan nesto preterano ne izdvaja. 

-- 3. Публика: просечна посета и попуњеност по стадиону; утакмице без податка о посети и
-- утакмица без публике.
    SELECT s.stadium_name, s.capacity,
           ROUND(AVG(m.attendance), 0) AS prosecna_poseta, 
           ROUND(AVG(m.attendance) / s.capacity * 100, 0) AS `popunjenost u %`,
           COUNT(m.match_id) - COUNT(attendance) AS utakmice_bez_podatka_o_poseti
    FROM stadiums AS s
    JOIN matches AS m ON m.stadium_id = s.stadium_id
    JOIN teams AS t ON m.home_team_id = t.team_id OR m.away_team_id = t.team_id
    WHERE m.season = '2024/25'
    GROUP BY s.stadium_name, s.capacity;
-- 4. Судије: за сваког судију број утакмица и картони по утакмици.
    SELECT r.referee_id, r.referee_name, 
           COUNT(DISTINCT m.match_id) AS br_utakmica,
           COUNT(me.match_id) AS ukupno_kartona,
           COUNT(me.match_id) / COUNT(DISTINCT m.match_id) AS kartoni_po_utakmici
    FROM referees AS r
    JOIN matches AS m ON r.referee_id = m.referee_id
    LEFT JOIN match_events AS me ON m.match_id = me.match_id AND me.event_type IN('yellow_card','second_yellow', 'red_card')
    WHERE season = '2024/25'
    GROUP BY r.referee_id, r.referee_name;
-- 5. Играчи: пет најбољих стрелаца и пет најбољих асистената.
  (
        SELECT 'strelac' AS kategorija, p.player_id, p.first_name, p.last_name, t.team_name, COUNT(*) AS `broj_gol/asist`
    FROM teams AS t
    JOIN matches AS m ON m.home_team_id = t.team_id OR m.away_team_id = t.team_id
    JOIN match_events AS me ON me.match_id = m.match_id
    JOIN players AS p ON p.player_id = me.player_id
    WHERE m.season = '2024/25' AND me.event_type IN('goal', 'penalty_goal')
    GROUP BY p.player_id, p.first_name, p.last_name, t.team_name
    ORDER BY `broj_gol/asist` DESC
    LIMIT 5
    )
    UNION ALL 
    (
        SELECT 'asistent' AS kategorija, p.player_id, p.first_name, p.last_name, t.team_name, COUNT(*) AS `broj_gol/asist`
    FROM teams AS t
    JOIN matches AS m ON m.home_team_id = t.team_id OR m.away_team_id = t.team_id
    JOIN match_events AS me ON me.match_id = m.match_id
    JOIN players AS p ON p.player_id = me.related_player_id
    WHERE m.season = '2024/25' AND me.event_type IN('goal', 'penalty_goal')
    GROUP BY p.player_id, p.first_name, p.last_name, t.team_name
    ORDER BY `broj_gol/asist` DESC
    LIMIT 5);
-- 6. Квалитет података: бар два проблема на која сте наишли у подацима (на пример утакмица
-- чији резултат се не слаже са догађајима, догађаји са непостојећим играчем, дан без
-- тренера), са упитима који их проналазе.
    
    SELECT ms.team_id, team_name, ms.manager_name, ms.start_date, ms.end_date
    FROM teams AS t
    JOIN manager_spells AS ms ON ms.team_id = t.team_id 
    WHERE ms.team_id = 7 
    ORDER BY ms.start_date; -- Tim Castlebrook United uporno ima problem sa trenerima iz sezone u sezonu, po vise njih vode ekipu.

    SELECT r.*
    FROM referees AS r
    LEFT JOIN matches AS m ON m.referee_id = r.referee_id
    WHERE m.referee_id IS NULL; -- Sudija koji u obe sezone, 761 utakmici nije sudio ni jednu jedinu utakmi
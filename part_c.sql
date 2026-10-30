-- Део В - прозорске функције
-- Свако питање мора да користи бар једну прозорску функцију.
-- 1. Колики удео у укупном броју голова лиге у сезони 2024/25 има сваки клуб? Ко има највећи
-- удео?
    WITH po_klubu AS (
        SELECT t.team_name, 
        SUM(CASE WHEN m.home_team_id = t.team_id THEN m.home_goals ELSE m.away_goals END) AS golovi
    FROM matches AS m
    JOIN teams AS t ON m.home_team_id = t.team_id OR m.away_team_id = t.team_id
    WHERE season = '2024/25'
    GROUP BY t.team_name
    )
    SELECT team_name, ROUND(golovi/SUM(golovi) OVER ()*100, 2) AS udeo
    FROM po_klubu
    ORDER BY udeo DESC;
   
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
-- 4. За домаће утакмице клуба Northport United у сезони 2024/25 прикажите посету и промену у односу на претходну домаћу утакмицу. Где је највећи пад?
-- 5. Пратите бодове клуба Northport City утакмицу по утакмицу у сезони 2024/25. У којој утакмици по реду и ког датума је прешао 50 бодова?
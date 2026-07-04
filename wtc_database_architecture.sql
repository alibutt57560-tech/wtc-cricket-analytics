SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public';



-- First, safely delete the old views so we can upgrade them
DROP VIEW IF EXISTS vw_batting_stats CASCADE;
DROP VIEW IF EXISTS vw_bowling_stats CASCADE;
DROP VIEW IF EXISTS vw_allrounder_stats CASCADE;

-- ====================================================================
-- 1. CREATE BATTING MASTER VIEW
-- Evaluates all batters based on total runs, average, and boundary efficiency.
-- ====================================================================
CREATE VIEW vw_batting_stats AS
SELECT 
    player_name,
    team,
    COUNT(match_id) AS total_innings,
    SUM(runs) AS total_runs,
    MAX(runs) AS highest_score,
    ROUND(AVG(runs)::numeric, 2) AS batting_average,
    ROUND((SUM(fours * 4 + sixes * 6) * 100.0 / NULLIF(SUM(runs), 0))::numeric, 2) AS boundary_run_percentage
FROM batting
GROUP BY player_name, team
HAVING SUM(runs) > 50 
ORDER BY total_runs DESC;


-- ====================================================================
-- 2. CREATE BOWLING MASTER VIEW
-- Evaluates all bowlers based on wickets, economy, and bowling average.
-- ====================================================================
CREATE VIEW vw_bowling_stats AS
SELECT 
    bowler_name AS player_name,
    team,
    SUM(wickets) AS total_wickets,
    ROUND(AVG(economy)::numeric, 2) AS average_economy,
    ROUND((SUM(runs) * 1.0 / NULLIF(SUM(wickets), 0))::numeric, 2) AS bowling_average,
    SUM(maidens) AS total_maidens
FROM bowling
GROUP BY bowler_name, team
HAVING SUM(overs) >= 10 
ORDER BY total_wickets DESC;




DROP VIEW IF EXISTS vw_allrounder_stats CASCADE;

-- ====================================================================
-- 3. CREATE ALL-ROUNDER MASTER VIEW (BULLETPROOF FIX)
-- Combines Batting and Bowling totals using Name AND Team to prevent cross-joins.
-- ====================================================================
CREATE VIEW vw_allrounder_stats AS
WITH PlayerBatting AS (
    SELECT 
        player_name,
        team,
        SUM(runs) AS total_runs,
        AVG(runs) AS batting_average
    FROM batting
    GROUP BY player_name, team
),
PlayerBowling AS (
    SELECT 
        bowler_name,
        team,
        SUM(wickets) AS total_wickets,
        SUM(runs) AS runs_conceded
    FROM bowling
    GROUP BY bowler_name, team
)
SELECT 
    bat.player_name,
    bat.team,
    bat.total_runs,
    ROUND(bat.batting_average::numeric, 2) AS batting_average,
    bowl.total_wickets,
    ROUND((bowl.runs_conceded * 1.0 / NULLIF(bowl.total_wickets, 0))::numeric, 2) AS bowling_average,
    -- Custom MVP Score: (Runs * 0.5) + (Wickets * 20)
    ROUND((bat.total_runs * 0.5 + bowl.total_wickets * 20)::numeric, 2) AS mvp_score
FROM PlayerBatting bat
JOIN PlayerBowling bowl 
  ON bat.player_name = bowl.bowler_name 
 AND bat.team = bowl.team   -- <--- THIS IS THE MAGIC FIX!
WHERE bat.total_runs > 100 AND bowl.total_wickets > 5 
ORDER BY mvp_score DESC;



--  Output of Most runs,wickets & all rounder
SELECT * FROM vw_batting_stats;



SELECT * FROM vw_bowling_stats;

SELECT * FROM vw_allrounder_stats;
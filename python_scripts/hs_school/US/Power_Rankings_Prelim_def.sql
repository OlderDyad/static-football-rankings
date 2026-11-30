
CREATE FUNCTION [dbo].[Power_Rankings_Prelim]
(
    @LeagueType VARCHAR(50),
    @Season INT
)
RETURNS TABLE
AS
RETURN
(
    WITH Win AS (   -- seeding window: +/- N seasons (LeagueConfig.Seed_Window; HS 2, college 15)
        SELECT ISNULL((SELECT Seed_Window FROM dbo.LeagueConfig WHERE LeagueType = @LeagueType), 2) AS N
    ),
    SeasonRankings AS (
        SELECT Home AS CanonicalTeamName, Season,
               Avg_Of_Avg_Of_Home_Modified_Score, Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss,
               Avg_Of_Avg_Of_Home_Modified_Log_Score, Max_Min_Margin, Max_Performance, Min_Performance,
               Offense, Defense, Best_Worst_Win_Loss
        FROM pRankings, Win
        WHERE @LeagueType = '4' AND Season BETWEEN @Season - Win.N AND @Season + Win.N
          AND Season <> @Season AND Week = 52
        UNION ALL
        SELECT Home, Season,
               Avg_Of_Avg_Of_Home_Modified_Score, Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss,
               Avg_Of_Avg_Of_Home_Modified_Log_Score, Max_Min_Margin, Max_Performance, Min_Performance,
               Offense, Defense, Best_Worst_Win_Loss
        FROM HS_Rankings, Win
        WHERE @LeagueType = '1' AND Season BETWEEN @Season - Win.N AND @Season + Win.N
          AND Season <> @Season AND Week = 52
        UNION ALL
        SELECT Home, Season,
               Avg_Of_Avg_Of_Home_Modified_Score, Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss,
               Avg_Of_Avg_Of_Home_Modified_Log_Score, Max_Min_Margin, Max_Performance, Min_Performance,
               Offense, Defense, Best_Worst_Win_Loss
        FROM College_Rankings, Win
        WHERE @LeagueType = '2' AND Season BETWEEN @Season - Win.N AND @Season + Win.N
          AND Season <> @Season AND Week = 52
        UNION ALL
        SELECT Home, Season,
               Avg_Of_Avg_Of_Home_Modified_Score, Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss,
               Avg_Of_Avg_Of_Home_Modified_Log_Score, Max_Min_Margin, Max_Performance, Min_Performance,
               Offense, Defense, Best_Worst_Win_Loss
        FROM NFL_Rankings, Win
        WHERE @LeagueType = '3' AND Season BETWEEN @Season - Win.N AND @Season + Win.N
          AND Season <> @Season AND Week = 52
    ),
    TeamSeasons AS (
        SELECT DISTINCT TeamName, @Season AS Season
        FROM (
            SELECT s.Home AS TeamName FROM pScores s WHERE @LeagueType = '4' AND s.Season = @Season AND s.Home IS NOT NULL AND s.Home <> ''
            UNION SELECT s.Visitor FROM pScores s WHERE @LeagueType = '4' AND s.Season = @Season AND s.Visitor IS NOT NULL AND s.Visitor <> ''
            UNION SELECT s.Home FROM HS_Scores s WHERE @LeagueType = '1' AND s.Season = @Season AND s.Home IS NOT NULL AND s.Home <> ''
            UNION SELECT s.Visitor FROM HS_Scores s WHERE @LeagueType = '1' AND s.Season = @Season AND s.Visitor IS NOT NULL AND s.Visitor <> ''
            UNION SELECT s.Home FROM College_Scores s WHERE @LeagueType = '2' AND s.Season = @Season AND s.Home IS NOT NULL AND s.Home <> ''
            UNION SELECT s.Visitor FROM College_Scores s WHERE @LeagueType = '2' AND s.Season = @Season AND s.Visitor IS NOT NULL AND s.Visitor <> ''
            UNION SELECT s.Home FROM NFL_Scores s WHERE @LeagueType = '3' AND s.Season = @Season AND s.Home IS NOT NULL AND s.Home <> ''
            UNION SELECT s.Visitor FROM NFL_Scores s WHERE @LeagueType = '3' AND s.Season = @Season AND s.Visitor IS NOT NULL AND s.Visitor <> ''
        ) AS AllParticipatingTeamsInSeason
    ),
    AggregatedRankings AS (
        SELECT ts.TeamName, ts.Season,
               AVG(COALESCE(sr.Avg_Of_Avg_Of_Home_Modified_Score, 0)) AS Avg_Of_Avg_Of_Home_Modified_Score,
               AVG(COALESCE(sr.Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss, 0)) AS Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss,
               AVG(COALESCE(sr.Avg_Of_Avg_Of_Home_Modified_Log_Score, 0)) AS Avg_Of_Avg_Of_Home_Modified_Log_Score,
               AVG(COALESCE(sr.Max_Min_Margin, 0)) AS Max_Min_Margin,
               MAX(COALESCE(sr.Max_Performance, 0)) AS Max_Performance,
               MIN(COALESCE(sr.Min_Performance, 0)) AS Min_Performance,
               AVG(COALESCE(sr.Offense, 0)) AS Offense,
               AVG(COALESCE(sr.Defense, 0)) AS Defense,
               AVG(COALESCE(sr.Best_Worst_Win_Loss, 0)) AS Best_Worst_Win_Loss,
               COUNT(sr.Season) AS SeasonsCount
        FROM TeamSeasons ts
        LEFT JOIN SeasonRankings sr ON ts.TeamName = sr.CanonicalTeamName
        GROUP BY ts.TeamName, ts.Season
    )
    SELECT ar.Season, ar.TeamName AS Home,
           CASE WHEN ar.SeasonsCount = 0 THEN 0 ELSE ar.Avg_Of_Avg_Of_Home_Modified_Score END AS Avg_Of_Avg_Of_Home_Modified_Score,
           CASE WHEN ar.SeasonsCount = 0 THEN 0 ELSE ar.Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss END AS Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss,
           CASE WHEN ar.SeasonsCount = 0 THEN 0 ELSE ar.Avg_Of_Avg_Of_Home_Modified_Log_Score END AS Avg_Of_Avg_Of_Home_Modified_Log_Score,
           CASE WHEN ar.SeasonsCount = 0 THEN 0 ELSE ar.Max_Min_Margin END AS Max_Min_Margin,
           CASE WHEN ar.SeasonsCount = 0 THEN 0 ELSE ar.Max_Performance END AS Max_Performance,
           CASE WHEN ar.SeasonsCount = 0 THEN 0 ELSE ar.Min_Performance END AS Min_Performance,
           CASE WHEN ar.SeasonsCount = 0 THEN 0 ELSE ar.Offense END AS Offense,
           CASE WHEN ar.SeasonsCount = 0 THEN 0 ELSE ar.Defense END AS Defense,
           CASE WHEN ar.SeasonsCount = 0 THEN 0 ELSE ar.Best_Worst_Win_Loss END AS Best_Worst_Win_Loss
    FROM AggregatedRankings ar
    WHERE ar.Season = @Season
);

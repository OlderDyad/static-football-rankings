SET NOCOUNT ON;
SELECT Week, N = COUNT(*), Added = MAX(Date_Added) FROM dbo.HS_Rankings WHERE Season = 2026 AND Week >= 48 GROUP BY Week;
SELECT Season, Week, N = COUNT(*), Added = MAX(Date_Added) FROM dbo.HS_Rankings WHERE Season IN (2025, 2022, 2004) AND Week = 52 GROUP BY Season, Week;
SELECT Def = OBJECT_DEFINITION(OBJECT_ID('dbo.GetLatestSeasonTeams'));

SET NOCOUNT ON;
SELECT N = 'Loop_Query_Step_5', Def = OBJECT_DEFINITION(OBJECT_ID('dbo.Loop_Query_Step_5'))
UNION ALL SELECT 'ScoresWinLoss', OBJECT_DEFINITION(OBJECT_ID('dbo.ScoresWinLoss'))
UNION ALL SELECT 'CleanupRankingTables', OBJECT_DEFINITION(OBJECT_ID('dbo.CleanupRankingTables'));
SELECT * FROM dbo.LeagueConfig;
SELECT Season, Weeks = COUNT(DISTINCT Week), MaxW = MAX(Week) FROM dbo.HS_Rankings WHERE Season IN (2020,2021,2022,2023,2024) GROUP BY Season;

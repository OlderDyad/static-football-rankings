SET NOCOUNT ON;
SELECT N = 'Power_Rankings_Prelim', Def = OBJECT_DEFINITION(OBJECT_ID('dbo.Power_Rankings_Prelim'))
UNION ALL SELECT 'Loop_Query_Step_6', OBJECT_DEFINITION(OBJECT_ID('dbo.Loop_Query_Step_6'));
SELECT TOP 60 Season, StepDescription, RowsProcessed, LogTime, Comments FROM dbo.RankingsProcessLog
WHERE StepDescription = 'Season Complete' AND Season IN (1926,1928,2002,2003,2004,2012,2021,2022,2023) ORDER BY LogTime DESC;

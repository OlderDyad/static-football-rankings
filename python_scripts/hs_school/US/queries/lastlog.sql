SET NOCOUNT ON;
SELECT TOP 8 Season, StepDescription, RowsProcessed, LogTime, Comments FROM dbo.RankingsProcessLog ORDER BY LogTime DESC;
SELECT Step4 = OBJECT_DEFINITION(OBJECT_ID('dbo.Loop_Query_Step_4'));

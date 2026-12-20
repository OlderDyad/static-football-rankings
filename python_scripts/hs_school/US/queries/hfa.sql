SET NOCOUNT ON;
SELECT N = 'Loop_Query_Step_2', Def = OBJECT_DEFINITION(OBJECT_ID('dbo.Loop_Query_Step_2'))
UNION ALL SELECT 'Loop_Query_Step_3', OBJECT_DEFINITION(OBJECT_ID('dbo.Loop_Query_Step_3'))
UNION ALL SELECT 'Loop_Query_Step_1', OBJECT_DEFINITION(OBJECT_ID('dbo.Loop_Query_Step_1'));
SELECT Neutral = ISNULL(CAST(Neutral AS varchar(5)), 'NULL'), Games = COUNT(*), AvgMargin = AVG(CAST(Home_Score - Visitor_Score AS float))
FROM dbo.HS_Scores WHERE Season >= 2004 AND Home_Score IS NOT NULL GROUP BY Neutral;
SELECT Neutral = ISNULL(CAST(Neutral AS varchar(5)), 'NULL'), Games = COUNT(*) FROM dbo.ScoresWinLossResults WHERE Season = 2025 GROUP BY Neutral;

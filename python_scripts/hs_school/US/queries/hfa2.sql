SET NOCOUNT ON;
SELECT N = 'GetScores', Def = OBJECT_DEFINITION(OBJECT_ID('dbo.GetScores'));
SELECT TOP 10 w.Season, w.Home, w.Visitor, w.Home_Score, w.Visitor_Score, w.Margin, w.Adjusted_Margin, w.Neutral, sNeutral = s.Neutral
FROM dbo.ScoresWinLossResults w LEFT JOIN dbo.HS_Scores s ON CAST(s.ID AS varchar(36)) = w.ID WHERE w.Season = 2025;
SELECT Season, Games = COUNT(*), HFAapplied = SUM(CASE WHEN Adjusted_Margin <> Margin THEN 1 ELSE 0 END), NeutralNull = SUM(CASE WHEN Neutral IS NULL THEN 1 ELSE 0 END)
FROM dbo.ScoresWinLossResults WHERE Season IN (1925, 1960, 2000, 2015, 2024, 2025, 2026) GROUP BY Season ORDER BY Season;
SELECT c.name, t = TYPE_NAME(c.user_type_id) FROM sys.columns c WHERE c.object_id = OBJECT_ID('dbo.ScoresWinLossResults') AND c.name IN ('Neutral','Margin','Adjusted_Margin','ID');
SELECT Season, Games = COUNT(*), N0 = SUM(CASE WHEN Neutral = 0 THEN 1 ELSE 0 END), N1 = SUM(CASE WHEN Neutral = 1 THEN 1 ELSE 0 END), NNull = SUM(CASE WHEN Neutral IS NULL THEN 1 ELSE 0 END)
FROM dbo.HS_Scores WHERE Season IN (1925, 1960, 2000, 2015, 2024, 2025, 2026) GROUP BY Season ORDER BY Season;

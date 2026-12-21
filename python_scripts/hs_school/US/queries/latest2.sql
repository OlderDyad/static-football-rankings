SET NOCOUNT ON;
SELECT Season, Added = MAX(Date_Added) FROM dbo.HS_Rankings WHERE Week = 52 AND Season BETWEEN 2003 AND 2026 GROUP BY Season ORDER BY Season;
SELECT TOP 3 Season, StepDescription, LogTime, Comments FROM dbo.RankingsProcessLog ORDER BY LogTime DESC;

SET NOCOUNT ON;
SELECT Season, N = COUNT(*), M = AVG(Combined_Rating), SD = STDEV(Combined_Rating) FROM dbo.HS_Rankings WHERE Week = 52 GROUP BY Season ORDER BY Season;

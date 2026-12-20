SET NOCOUNT ON;
;WITH g AS (
  SELECT s.Season, s.Neutral, M = s.Home_Score - s.Visitor_Score, D = (h.Avg_Of_Avg_Of_Home_Modified_Score - v.Avg_Of_Avg_Of_Home_Modified_Score)
  FROM dbo.HS_Scores s
  JOIN dbo.HS_Rankings h ON h.Season = s.Season AND h.Week = 52 AND h.Home = s.Home
  JOIN dbo.HS_Rankings v ON v.Season = s.Season AND v.Week = 52 AND v.Home = s.Visitor
  WHERE s.Season BETWEEN 2010 AND 2025 AND s.Home_Score IS NOT NULL AND ISNULL(s.Forfeit, 0) = 0)
SELECT Era = CASE WHEN Season < 2025 THEN '2010-2024' ELSE '2025' END, Neutral = ISNULL(CAST(Neutral AS varchar(5)), 'NULL'),
       Games = COUNT(*), MeanResidual = AVG(CAST(M - D AS float)), RMSE = SQRT(AVG(SQUARE(CAST(M - D AS float))))
FROM g GROUP BY CASE WHEN Season < 2025 THEN '2010-2024' ELSE '2025' END, Neutral ORDER BY 1, 2;

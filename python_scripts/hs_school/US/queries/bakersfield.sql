SET NOCOUNT ON;
SELECT s.ID, s.Season, s.Date, s.Home, s.Home_Score, s.Visitor, s.Visitor_Score, s.Neutral, s.Forfeit, s.Source
FROM dbo.HS_Scores s WHERE s.Season BETWEEN 1928 AND 1931 AND (s.Home LIKE '%Bakersfield%' OR s.Visitor LIKE '%Bakersfield%' OR s.Home LIKE 'Maricopa%' OR s.Visitor LIKE 'Maricopa%')
ORDER BY s.Season, s.Date;
SELECT r.Season, r.Home, CR = r.Combined_Rating, r.Avg_Of_Avg_Of_Home_Modified_Score FROM dbo.HS_Rankings r
WHERE r.Week = 52 AND r.Season BETWEEN 1928 AND 1931 AND (r.Home LIKE '%Bakersfield%' OR r.Home LIKE 'Maricopa%' OR r.Home LIKE '%Taft%')
ORDER BY r.Season, r.Combined_Rating DESC;

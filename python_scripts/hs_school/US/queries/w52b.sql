SET NOCOUNT ON;
SELECT Season, Week, N = COUNT(*), Added = MAX(Date_Added) FROM dbo.HS_Rankings WHERE (Season = 2026 AND Week >= 51) OR (Season = 1969 AND Week = 52) GROUP BY Season, Week;
SELECT Season, Week, Home, Combined_Rating FROM dbo.HS_Rankings WHERE Home = 'Allen (TX)' AND Season = 2026 AND Week >= 50;

SET NOCOUNT ON;
SELECT Rows = COUNT(*), Eligible = SUM(CAST(Eligible AS int)), NotConnected = SUM(CASE WHEN Connected = 0 THEN 1 ELSE 0 END),
       NonVarsity = SUM(CASE WHEN Connected = 1 AND Non_Varsity = 1 THEN 1 ELSE 0 END), NoRating = SUM(CASE WHEN Combined_Rating IS NULL THEN 1 ELSE 0 END)
FROM dbo.HS_TeamSeason_Connectivity;
SELECT TOP 25 C.Season, C.Team, CR = CAST(C.Combined_Rating AS decimal(6,1)), Adj = CAST(C.Adjusted_Rating AS decimal(6,1)), SE = CAST(C.SE AS decimal(5,1)), C.Games
FROM dbo.HS_TeamSeason_Connectivity C WHERE C.Eligible = 1 AND ((C.Season < 1950 AND C.Games >= 5) OR (C.Season >= 1950 AND C.Games >= 8))
ORDER BY C.Adjusted_Rating DESC;
SELECT r.Season, r.Home FROM dbo.HS_Rankings r WHERE r.Week = 52 AND r.Season = 2025
  AND NOT EXISTS (SELECT 1 FROM dbo.HS_TeamSeason_Connectivity c WHERE c.Season = r.Season AND c.Team = r.Home);

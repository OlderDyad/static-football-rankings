SET NOCOUNT ON;
SELECT Season, Comp_Size, Teams = COUNT(*), States = STRING_AGG(CAST(RIGHT(RTRIM(Team), 4) AS varchar(max)), '') WITHIN GROUP (ORDER BY Team)
FROM dbo.HS_TeamSeason_Connectivity WHERE Season BETWEEN 2016 AND 2026 AND Connected = 0 AND Comp_Size >= 30 GROUP BY Season, Comp_Size ORDER BY Season, Comp_Size DESC;
SELECT c.Season, c.Team, c.Connected, c.Comp_Size, c.Games FROM dbo.HS_TeamSeason_Connectivity c
WHERE c.Season = 2022 AND (c.Team LIKE '%Standing Rock%' OR c.Team LIKE 'Rosholt%' OR c.Team LIKE '%Mahpiya Luta%' OR c.Team LIKE 'Fargo Davies%' OR c.Team LIKE '%Maple River%');
SELECT s.Date, s.Home, s.Home_Score, s.Visitor, s.Visitor_Score FROM dbo.HS_Scores s WHERE s.Season = 2022 AND (s.Home LIKE '%Standing Rock%' OR s.Visitor LIKE '%Standing Rock%') ORDER BY s.Date;

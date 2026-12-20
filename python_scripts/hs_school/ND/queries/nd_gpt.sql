SET NOCOUNT ON;
SELECT Season, Teams = COUNT(*), AvgGames = AVG(CAST(Games AS float)), Under7 = SUM(CASE WHEN Games < 7 THEN 1 ELSE 0 END)
FROM dbo.HS_TeamSeason_Connectivity WHERE Team LIKE '%(ND)' AND Season BETWEEN 2016 AND 2026 GROUP BY Season ORDER BY Season;
SELECT Team, Games FROM dbo.HS_TeamSeason_Connectivity WHERE Team LIKE '%(ND)' AND Season = 2022 AND Games < 7 ORDER BY Games;

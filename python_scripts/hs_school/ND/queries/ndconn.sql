SET NOCOUNT ON;
SELECT Season, Teams = COUNT(*), Main = SUM(CASE WHEN Network = 'Main' THEN 1 ELSE 0 END), Regional = SUM(CASE WHEN Network = 'Regional' THEN 1 ELSE 0 END),
  Isolated = SUM(CASE WHEN Network = 'Isolated' THEN 1 ELSE 0 END), GroupSize = MAX(CASE WHEN Network = 'Regional' THEN Comp_Size END),
  MedSE = CAST(AVG(SE) AS decimal(5,1)), AvgCR = CAST(AVG(Combined_Rating) AS decimal(6,1)), AvgAdj = CAST(AVG(Adjusted_Rating) AS decimal(6,1))
FROM dbo.HS_TeamSeason_Connectivity WHERE Team LIKE '%(ND)' AND Season BETWEEN 2004 AND 2026 GROUP BY Season ORDER BY Season;
SELECT Network, N = COUNT(*) FROM dbo.HS_TeamSeason_Connectivity GROUP BY Network;

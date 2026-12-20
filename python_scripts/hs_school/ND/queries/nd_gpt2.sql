SET NOCOUNT ON;
SELECT Season, Teams = COUNT(*), AvgGames = CAST(AVG(CAST(g AS float)) AS decimal(4,1)), Under7 = SUM(CASE WHEN g < 7 THEN 1 ELSE 0 END),
  Interstate = (SELECT COUNT(*) FROM dbo.HS_Scores s WHERE s.Season = y.Season AND s.Home_Score IS NOT NULL AND ISNULL(s.Forfeit,0) = 0
     AND ((s.Home LIKE '%(ND)' AND s.Visitor NOT LIKE '%(ND)') OR (s.Visitor LIKE '%(ND)' AND s.Home NOT LIKE '%(ND)')))
FROM (SELECT Season, T, g = COUNT(*) FROM (SELECT Season, T = Home FROM dbo.HS_Scores WHERE Season BETWEEN 2004 AND 2026 AND Home_Score IS NOT NULL
      UNION ALL SELECT Season, Visitor FROM dbo.HS_Scores WHERE Season BETWEEN 2004 AND 2026 AND Home_Score IS NOT NULL) x WHERE T LIKE '%(ND)' GROUP BY Season, T) y
GROUP BY Season ORDER BY Season;

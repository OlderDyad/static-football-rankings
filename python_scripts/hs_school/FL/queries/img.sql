SET NOCOUNT ON;
SELECT Team = x.T, Games = COUNT(*), MinS = MIN(x.Season), MaxS = MAX(x.Season) FROM (
  SELECT T = RTRIM(Home), Season FROM dbo.HS_Scores WHERE Home LIKE '%IMG%' UNION ALL SELECT RTRIM(Visitor), Season FROM dbo.HS_Scores WHERE Visitor LIKE '%IMG%') x
GROUP BY x.T ORDER BY x.T;
SELECT s.Date, s.Home, s.Home_Score, s.Visitor, s.Visitor_Score, s.Source, s.ID FROM dbo.HS_Scores s
WHERE s.Season = 2026 AND (s.Home LIKE '%IMG%' OR s.Visitor LIKE '%IMG%' OR s.Home LIKE '%Bayshore (FL)%' OR s.Visitor LIKE '%Bayshore (FL)%'
  OR s.Home LIKE '%Palmetto (FL)%' OR s.Visitor LIKE '%Palmetto (FL)%' OR s.Home LIKE '%North Port%' OR s.Visitor LIKE '%North Port%'
  OR s.Home LIKE '%Ida Baker%' OR s.Visitor LIKE '%Ida Baker%' OR s.Home LIKE '%Parrish%' OR s.Visitor LIKE '%Parrish%'
  OR s.Home LIKE '%Community School%' OR s.Visitor LIKE '%Community School%' OR s.Home LIKE '%Mount Dora Christian%' OR s.Visitor LIKE '%Mount Dora Christian%'
  OR s.Home LIKE '%Riverview (FL)%' OR s.Visitor LIKE '%Riverview (FL)%' OR s.Home LIKE '%Sarasota Riverview%' OR s.Visitor LIKE '%Sarasota Riverview%')
ORDER BY s.Date;
SELECT u.URL, u.ProperName FROM dbo.URL_ProperName_Mapping u WHERE u.URL LIKE '%img%' OR u.ProperName LIKE '%IMG%';

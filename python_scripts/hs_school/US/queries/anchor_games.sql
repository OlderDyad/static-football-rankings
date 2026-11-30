-- Interstate games for floating state-seasons, with pre-final ratings and residual (read-only)
SET NOCOUNT ON;
IF OBJECT_ID('tempdb..#t') IS NOT NULL DROP TABLE #t;
CREATE TABLE #t (St char(2), Season int);
INSERT #t VALUES ('SD',2003),('ND',2022),('HI',2012),('ME',2021),('NE',2018),('MO',1928),('IL',1920),('MN',1929),('MD',1966),('ND',1926);
IF OBJECT_ID('tempdb..#fr') IS NOT NULL DROP TABLE #fr;
;WITH f AS (SELECT Season, W = MAX(Week) FROM dbo.HS_Rankings WHERE Season IN (SELECT Season FROM #t) GROUP BY Season)
SELECT r.Season, Team = RTRIM(r.Home), CR = ISNULL(r.Combined_Rating, 0.958 * r.Avg_Of_Avg_Of_Home_Modified_Score + 2.791)
INTO #fr FROM dbo.HS_Rankings r JOIN f ON f.Season = r.Season AND f.W = r.Week;
SELECT t.St, s.Season, s.Date, s.Home, s.Home_Score, s.Visitor, s.Visitor_Score, s.Neutral,
  HCR = CAST(h.CR AS decimal(6,1)), VCR = CAST(v.CR AS decimal(6,1)),
  Resid = CAST((s.Home_Score - s.Visitor_Score) - ((h.CR - v.CR) / 0.958 + CASE WHEN ISNULL(s.Neutral,0)=1 THEN 0 ELSE 1.6 END) AS decimal(6,1)),
  s.Source, s.ID
FROM dbo.HS_Scores s JOIN #t t ON t.Season = s.Season
LEFT JOIN #fr h ON h.Season = s.Season AND h.Team = RTRIM(s.Home)
LEFT JOIN #fr v ON v.Season = s.Season AND v.Team = RTRIM(s.Visitor)
WHERE s.Home_Score IS NOT NULL AND ISNULL(s.Forfeit,0) = 0
  AND (RTRIM(s.Home) LIKE '%(' + t.St + ')' OR RTRIM(s.Visitor) LIKE '%(' + t.St + ')')
  AND SUBSTRING(RTRIM(s.Home), LEN(RTRIM(s.Home)) - 2, 2) <> SUBSTRING(RTRIM(s.Visitor), LEN(RTRIM(s.Visitor)) - 2, 2)
ORDER BY t.St, s.Season, s.Date;

SET NOCOUNT ON;
IF OBJECT_ID('tempdb..#g') IS NOT NULL DROP TABLE #g;
SELECT s.Season, s.Home, s.Visitor, s.Source,
  HS = SUBSTRING(RTRIM(s.Home), LEN(RTRIM(s.Home)) - 2, 2), VS = SUBSTRING(RTRIM(s.Visitor), LEN(RTRIM(s.Visitor)) - 2, 2)
INTO #g FROM dbo.HS_Scores s WHERE s.Season BETWEEN 2012 AND 2026 AND s.Home_Score IS NOT NULL AND (s.Home LIKE '%(ND)' OR s.Visitor LIKE '%(ND)');
SELECT Season, Games = COUNT(*), Interstate = SUM(CASE WHEN HS <> VS THEN 1 ELSE 0 END),
  MN = SUM(CASE WHEN 'MN' IN (HS, VS) THEN 1 ELSE 0 END), SD = SUM(CASE WHEN 'SD' IN (HS, VS) THEN 1 ELSE 0 END),
  MT = SUM(CASE WHEN 'MT' IN (HS, VS) THEN 1 ELSE 0 END), MB = SUM(CASE WHEN 'MB' IN (HS, VS) THEN 1 ELSE 0 END),
  Other = SUM(CASE WHEN HS <> VS AND NOT ('MN' IN (HS, VS) OR 'SD' IN (HS, VS) OR 'MT' IN (HS, VS) OR 'MB' IN (HS, VS)) THEN 1 ELSE 0 END),
  MaxPreps = SUM(CASE WHEN Source LIKE '%maxpreps%' THEN 1 ELSE 0 END), Altervista = SUM(CASE WHEN Source LIKE '%altervista%' THEN 1 ELSE 0 END)
FROM #g GROUP BY Season ORDER BY Season;
SELECT TOP 40 s.Season, s.Date, s.Home, s.Home_Score, s.Visitor, s.Visitor_Score, s.Source FROM dbo.HS_Scores s
WHERE s.Season IN (2021, 2022, 2023) AND ((s.Home LIKE '%(ND)' AND s.Visitor LIKE '%(MN)') OR (s.Home LIKE '%(MN)' AND s.Visitor LIKE '%(ND)'))
ORDER BY s.Season, s.Date;

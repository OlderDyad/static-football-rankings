SET NOCOUNT ON;
IF OBJECT_ID('tempdb..#r') IS NOT NULL DROP TABLE #r;
SELECT s.ID, s.Season, s.Date, Home = RTRIM(s.Home), Visitor = RTRIM(s.Visitor), s.Home_Score, s.Visitor_Score INTO #r
FROM dbo.HS_Scores s WHERE s.BatchID BETWEEN 76 AND 76 AND s.Season BETWEEN 2023 AND 2023 AND s.Source LIKE '%maxpreps.com/%/[0-9][0-9]-[0-9][0-9]/%';
IF OBJECT_ID('tempdb..#o') IS NOT NULL DROP TABLE #o;
SELECT s.ID, s.Season, s.Date, Home = RTRIM(s.Home), Visitor = RTRIM(s.Visitor), s.Home_Score, s.Visitor_Score INTO #o
FROM dbo.HS_Scores s WHERE s.Season BETWEEN 2023 AND 2023 AND NOT (ISNULL(s.BatchID, -1) BETWEEN 57 AND 76 AND s.Source LIKE '%maxpreps.com/%/[0-9][0-9]-[0-9][0-9]/%')
  AND (s.Home LIKE '%(ND)' OR s.Visitor LIKE '%(ND)');
SELECT r.Season, NewID_ = r.ID, OldID = o.ID, RHome = r.Home, RHS = r.Home_Score, RVis = r.Visitor, RVS = r.Visitor_Score, OHome = o.Home, OHS = o.Home_Score, OVis = o.Visitor, OVS = o.Visitor_Score
FROM #r r JOIN #o o ON o.Season = r.Season AND ABS(DATEDIFF(day, r.Date, o.Date)) <= 1
 AND ((r.Home_Score = o.Home_Score AND r.Visitor_Score = o.Visitor_Score) OR (r.Home_Score = o.Visitor_Score AND r.Visitor_Score = o.Home_Score))
 AND (r.Home IN (o.Home, o.Visitor) OR r.Visitor IN (o.Home, o.Visitor));
SELECT Season, Reimported = COUNT(*) FROM #r GROUP BY Season ORDER BY Season;
SELECT Mapping_URL = REPLACE(g.opponent_maxpreps_url, '/' + b.season_slug + '/', '/'), games_lost = COUNT(*), seasons = COUNT(DISTINCT g.batch_id),
       sample_name = REPLACE(REPLACE(MIN(g.opponent_name_raw), CHAR(10), ' '), CHAR(13), '')
FROM dbo.games_raw g JOIN dbo.scraping_batches b ON b.batch_id = g.batch_id
LEFT JOIN dbo.URL_ProperName_Mapping m ON REPLACE(g.opponent_maxpreps_url, '/' + b.season_slug + '/', '/') = m.URL
WHERE g.batch_id BETWEEN 76 AND 76 AND m.ProperName IS NULL AND g.opponent_maxpreps_url <> '' AND g.opponent_maxpreps_url NOT LIKE '%pseudo_schools%'
GROUP BY REPLACE(g.opponent_maxpreps_url, '/' + b.season_slug + '/', '/') ORDER BY games_lost DESC;

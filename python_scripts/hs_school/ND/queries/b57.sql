SET NOCOUNT ON;
SELECT Raw = (SELECT COUNT(*) FROM dbo.games_raw WHERE batch_id = 57),
       RawTeams = (SELECT COUNT(DISTINCT primary_team_name) FROM dbo.games_raw WHERE batch_id = 57),
       Inserted = (SELECT COUNT(*) FROM dbo.HS_Scores WHERE BatchID = 57 AND Season = 2022);
SELECT st = (SELECT COUNT(*) FROM dbo.team_scraping_status WHERE batch_id = 57 AND status = 'failed');
DECLARE @slug varchar(10) = '22-23';
SELECT Mapping_URL = REPLACE(g.opponent_maxpreps_url, '/' + @slug + '/', '/'), games_lost = COUNT(*), sample_name = MIN(g.opponent_name_raw)
FROM dbo.games_raw g LEFT JOIN dbo.URL_ProperName_Mapping m ON REPLACE(g.opponent_maxpreps_url, '/' + @slug + '/', '/') = m.URL
WHERE g.batch_id = 57 AND m.ProperName IS NULL AND g.opponent_maxpreps_url <> '' AND g.opponent_maxpreps_url NOT LIKE '%pseudo_schools%'
GROUP BY REPLACE(g.opponent_maxpreps_url, '/' + @slug + '/', '/') ORDER BY games_lost DESC;
SELECT Src = CASE WHEN Source LIKE '%/22-23/%' THEN 'reimport' WHEN Source LIKE '%maxpreps%' THEN 'old maxpreps' ELSE 'other' END, Games = COUNT(*)
FROM dbo.HS_Scores WHERE Season = 2022 AND (Home LIKE '%(ND)' OR Visitor LIKE '%(ND)') GROUP BY CASE WHEN Source LIKE '%/22-23/%' THEN 'reimport' WHEN Source LIKE '%maxpreps%' THEN 'old maxpreps' ELSE 'other' END;
SELECT TOP 15 Date, Home, Home_Score, Visitor, Visitor_Score, Source FROM dbo.HS_Scores WHERE BatchID = 57 AND Season = 2022 ORDER BY NEWID();
SELECT s.Date, s.Home, s.Home_Score, s.Visitor, s.Visitor_Score, s.Source FROM dbo.HS_Scores s
WHERE s.Season = 2022 AND (s.Home LIKE '%(ND)' OR s.Visitor LIKE '%(ND)') AND SUBSTRING(RTRIM(s.Home), LEN(RTRIM(s.Home)) - 2, 2) <> SUBSTRING(RTRIM(s.Visitor), LEN(RTRIM(s.Visitor)) - 2, 2) AND s.Source LIKE '%/22-23/%';

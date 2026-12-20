SET NOCOUNT ON;
SELECT URL = REPLACE(g.opponent_maxpreps_url, '/' + b.season_slug + '/', '/'), Season = b.season_year, g.primary_team_name, g.game_date, g.result_text
FROM dbo.games_raw g JOIN dbo.scraping_batches b ON b.batch_id = g.batch_id
LEFT JOIN dbo.URL_ProperName_Mapping m ON REPLACE(g.opponent_maxpreps_url, '/' + b.season_slug + '/', '/') = m.URL
WHERE g.batch_id BETWEEN 76 AND 76 AND m.ProperName IS NULL AND g.opponent_maxpreps_url <> '' AND g.opponent_maxpreps_url NOT LIKE '%pseudo_schools%';
SELECT s.Season, s.Date, Home = RTRIM(s.Home), Visitor = RTRIM(s.Visitor), s.Home_Score, s.Visitor_Score FROM dbo.HS_Scores s
WHERE s.Season BETWEEN 2023 AND 2023 AND (s.Home LIKE '%(ND)' OR s.Visitor LIKE '%(ND)' OR s.Home LIKE '%(SD)' OR s.Visitor LIKE '%(SD)' OR s.Home LIKE '%(MT)' OR s.Visitor LIKE '%(MT)' OR s.Home LIKE '%(MN)' OR s.Visitor LIKE '%(MN)');

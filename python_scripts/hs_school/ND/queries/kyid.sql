SET NOCOUNT ON;
SELECT ID FROM dbo.HS_Scores WHERE Season = 2022 AND Home = 'Bardstown Nelson County (KY)' AND Visitor = 'Inkster Midway-Minto (ND)';
SELECT g.opponent_name_raw, g.opponent_maxpreps_url, g.primary_team_name, g.result_text FROM dbo.games_raw g WHERE g.batch_id = 57 AND g.opponent_maxpreps_url LIKE '%nelson%';

SET NOCOUNT ON;
SELECT t.name, rows = SUM(p.rows), created = MAX(t.create_date)
FROM sys.tables t JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0,1)
WHERE t.name LIKE '%theor%' OR t.name LIKE '%sched%' OR t.name LIKE '%sim%' OR t.name LIKE '%synth%' OR t.name LIKE '%test%' OR t.name LIKE '%fake%' OR t.name LIKE '%model%'
GROUP BY t.name ORDER BY t.name;
SELECT s.ID, s.Season, s.Date, s.Home, s.Home_Score, s.Visitor, s.Visitor_Score, s.Neutral, s.Forfeit, s.Source
FROM dbo.HS_Scores s
WHERE (s.Season = 2003 AND (s.Home LIKE 'Britton%' OR s.Visitor LIKE 'Britton%' OR s.Home LIKE 'Menno%' OR s.Visitor LIKE 'Menno%' OR s.Home LIKE '%Stevens JV%' OR s.Visitor LIKE '%Stevens JV%'))
   OR (s.Season = 2022 AND (s.Home LIKE '%Midway-Minto%' OR s.Visitor LIKE '%Midway-Minto%' OR s.Home LIKE 'Bardstown Nelson County%' OR s.Visitor LIKE 'Bardstown Nelson County%'))
   OR (s.Season = 2012 AND (s.Home LIKE '%Damien (HI)%' OR s.Visitor LIKE '%Damien (HI)%'))
   OR (s.Season = 1928 AND (s.Home LIKE 'Tarkio%' OR s.Visitor LIKE 'Tarkio%' OR s.Home LIKE '%Wesleyan%' OR s.Visitor LIKE '%Wesleyan%'))
ORDER BY s.Season, s.Date;

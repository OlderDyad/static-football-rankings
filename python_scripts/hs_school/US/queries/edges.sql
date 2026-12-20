-- compact game graph for connected-component analysis (read-only)
SET NOCOUNT ON;
IF OBJECT_ID('tempdb..#t') IS NOT NULL DROP TABLE #t;
SELECT T, TID = DENSE_RANK() OVER (ORDER BY T) INTO #t FROM (SELECT T = RTRIM(Home) FROM dbo.HS_Scores UNION SELECT RTRIM(Visitor) FROM dbo.HS_Scores) x;
SELECT TID, T FROM #t;
SELECT s.Season, H = h.TID, V = v.TID
FROM dbo.HS_Scores s JOIN #t h ON h.T = RTRIM(s.Home) JOIN #t v ON v.T = RTRIM(s.Visitor)
WHERE s.Home_Score IS NOT NULL AND ISNULL(s.Forfeit, 0) = 0;

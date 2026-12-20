SET NOCOUNT ON;
IF OBJECT_ID('tempdb..#n') IS NOT NULL DROP TABLE #n;
SELECT Team = x.T, Games = COUNT(*), MinS = MIN(x.Season), MaxS = MAX(x.Season) INTO #n FROM (
  SELECT T = RTRIM(Home), Season FROM dbo.HS_Scores UNION ALL SELECT RTRIM(Visitor), Season FROM dbo.HS_Scores) x
WHERE x.T LIKE '% JV %' OR x.T LIKE '% JV' OR x.T LIKE '%Junior Varsity%' OR x.T LIKE '%Frosh%' OR x.T LIKE '%Freshm%' OR x.T LIKE '%Reserve%' OR x.T LIKE '% B Team%' OR x.T LIKE '%Sophomore%'
GROUP BY x.T;
SELECT Kind = CASE WHEN Team LIKE '%Frosh%' OR Team LIKE '%Freshm%' THEN 'Frosh' WHEN Team LIKE '%JV%' OR Team LIKE '%Junior Varsity%' THEN 'JV' ELSE 'Other' END,
       Teams = COUNT(*), Games = SUM(Games) FROM #n GROUP BY CASE WHEN Team LIKE '%Frosh%' OR Team LIKE '%Freshm%' THEN 'Frosh' WHEN Team LIKE '%JV%' OR Team LIKE '%Junior Varsity%' THEN 'JV' ELSE 'Other' END;
SELECT n.*, BestCR = (SELECT MAX(r.Combined_Rating) FROM dbo.HS_Rankings r WHERE r.Week = 52 AND RTRIM(r.Home) = n.Team) FROM #n n ORDER BY BestCR DESC;
SELECT t.* FROM dbo.HS_Top1000_Teams_of_AllTime t WHERE 1 = 0;

SET NOCOUNT ON;
IF OBJECT_ID('tempdb..#n') IS NOT NULL DROP TABLE #n;
SELECT DISTINCT T INTO #n FROM (SELECT T = RTRIM(Home) FROM dbo.HS_Scores WHERE BatchID = 57 AND Season = 2022 UNION SELECT RTRIM(Visitor) FROM dbo.HS_Scores WHERE BatchID = 57 AND Season = 2022) x;
SELECT n.T, OldGames2022 = (SELECT COUNT(*) FROM dbo.HS_Scores s WHERE s.Season = 2022 AND (s.BatchID IS NULL OR s.BatchID <> 57) AND (s.Home = n.T OR s.Visitor = n.T)),
       Games2024 = (SELECT COUNT(*) FROM dbo.HS_Scores s WHERE s.Season = 2024 AND (s.Home = n.T OR s.Visitor = n.T)),
       Urls = (SELECT COUNT(*) FROM dbo.URL_ProperName_Mapping m WHERE m.ProperName = n.T)
FROM #n n ORDER BY OldGames2022, n.T;
SELECT Bad = COUNT(*) FROM dbo.HS_Team_Names WHERE Team_Name LIKE '% St. [a-z]%';
SELECT TOP 30 Team_Name FROM dbo.HS_Team_Names WHERE Team_Name LIKE '% St. [a-z]%' ORDER BY Team_Name;
SELECT MapBad = COUNT(*) FROM dbo.URL_ProperName_Mapping WHERE ProperName LIKE '% St. [a-z]%';

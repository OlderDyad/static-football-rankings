SET NOCOUNT ON;
IF OBJECT_ID('tempdb..#r') IS NOT NULL DROP TABLE #r;
SELECT ID, Date, Home = RTRIM(Home), Visitor = RTRIM(Visitor), Home_Score, Visitor_Score INTO #r FROM dbo.HS_Scores WHERE BatchID = 57 AND Season = 2022;
IF OBJECT_ID('tempdb..#o') IS NOT NULL DROP TABLE #o;
SELECT ID, Date, Home = RTRIM(Home), Visitor = RTRIM(Visitor), Home_Score, Visitor_Score, Source INTO #o FROM dbo.HS_Scores
WHERE Season = 2022 AND ISNULL(BatchID, -1) <> 57 AND ISNULL(Source, '') NOT LIKE '%/22-23/%' AND (Home LIKE '%(ND)' OR Visitor LIKE '%(ND)' OR Home LIKE '%(SD)' OR Visitor LIKE '%(SD)' OR Home LIKE '%(MT)' OR Visitor LIKE '%(MT)' OR Home LIKE '%(KY)' OR Visitor LIKE '%(KY)');
SELECT r.ID AS NewID_, o.ID AS OldID, r.Date AS RDate, o.Date AS ODate, r.Home AS RHome, r.Home_Score AS RHS, r.Visitor AS RVis, r.Visitor_Score AS RVS,
       o.Home AS OHome, o.Home_Score AS OHS, o.Visitor AS OVis, o.Visitor_Score AS OVS,
       Shared = CASE WHEN r.Home IN (o.Home, o.Visitor) OR r.Visitor IN (o.Home, o.Visitor) THEN 1 ELSE 0 END
FROM #r r JOIN #o o ON ABS(DATEDIFF(day, r.Date, o.Date)) <= 1
 AND ((r.Home_Score = o.Home_Score AND r.Visitor_Score = o.Visitor_Score) OR (r.Home_Score = o.Visitor_Score AND r.Visitor_Score = o.Home_Score))
 AND (r.Home IN (o.Home, o.Visitor) OR r.Visitor IN (o.Home, o.Visitor)
      OR (LEFT(r.Home, 5) IN (LEFT(o.Home, 5), LEFT(o.Visitor, 5)) OR LEFT(r.Visitor, 5) IN (LEFT(o.Home, 5), LEFT(o.Visitor, 5))));
SELECT r.* FROM #r r;

-- State-season level check (read-only): average final-week rating of all the state's teams, games per team,
-- and how many games link the state to other states that season. A season whose whole level jumps while it
-- has few links to other states is "floating": its ratings are not anchored.
SET NOCOUNT ON;
IF OBJECT_ID('tempdb..#fr') IS NOT NULL DROP TABLE #fr;
;WITH f AS (SELECT Season, W = MAX(Week) FROM dbo.HS_Rankings WHERE Season < 2026 GROUP BY Season)
SELECT r.Season, Team = r.Home, CR = ISNULL(r.Combined_Rating, 0.958 * r.Avg_Of_Avg_Of_Home_Modified_Score + 2.791),
       St = SUBSTRING(RTRIM(r.Home), LEN(RTRIM(r.Home)) - 2, 2)
INTO #fr FROM dbo.HS_Rankings r JOIN f ON f.Season = r.Season AND f.W = r.Week
WHERE RTRIM(r.Home) LIKE '%([A-Z][A-Z])';
IF OBJECT_ID('tempdb..#g') IS NOT NULL DROP TABLE #g;
SELECT s.Season, HS = SUBSTRING(RTRIM(s.Home), LEN(RTRIM(s.Home)) - 2, 2), VS = SUBSTRING(RTRIM(s.Visitor), LEN(RTRIM(s.Visitor)) - 2, 2)
INTO #g FROM dbo.HS_Scores s WHERE s.Season < 2026 AND s.Home_Score IS NOT NULL AND ISNULL(s.Forfeit, 0) = 0;
IF OBJECT_ID('tempdb..#lv') IS NOT NULL DROP TABLE #lv;
SELECT f.St, f.Season, Teams = COUNT(*), AvgCR = AVG(f.CR), Top10Avg = AVG(CASE WHEN rk <= 10 THEN f.CR END)
INTO #lv FROM (SELECT *, rk = ROW_NUMBER() OVER (PARTITION BY St, Season ORDER BY CR DESC) FROM #fr) f GROUP BY f.St, f.Season;
IF OBJECT_ID('tempdb..#li') IS NOT NULL DROP TABLE #li;
SELECT St, Season, Games = SUM(G), Interstate = SUM(I) INTO #li FROM (
  SELECT St = HS, Season, G = 1, I = CASE WHEN HS <> VS THEN 1 ELSE 0 END FROM #g
  UNION ALL SELECT VS, Season, 1, CASE WHEN HS <> VS THEN 1 ELSE 0 END FROM #g WHERE HS <> VS) x GROUP BY St, Season;
SELECT l.St, l.Season, l.Teams, AvgCR = CAST(l.AvgCR AS decimal(6,1)), Top10Avg = CAST(l.Top10Avg AS decimal(6,1)),
       NbAvgCR = CAST((SELECT AVG(n.AvgCR) FROM #lv n WHERE n.St = l.St AND n.Season BETWEEN l.Season - 3 AND l.Season + 3 AND n.Season <> l.Season) AS decimal(6,1)),
       GamesPerTeam = CAST(1.0 * i.Games / NULLIF(l.Teams, 0) AS decimal(5,1)), i.Interstate
FROM #lv l LEFT JOIN #li i ON i.St = l.St AND i.Season = l.Season
ORDER BY l.St, l.Season;

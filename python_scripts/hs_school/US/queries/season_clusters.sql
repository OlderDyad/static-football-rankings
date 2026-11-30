-- Suspicious season clusters: a single season contributing several teams to a state's
-- all-time top 100 (final-week Combined Rating), far more than the neighbouring seasons.
-- A mistyped score or a false opponent can lift a whole connected group. Read-only.
SET NOCOUNT ON;
IF OBJECT_ID('tempdb..#fr') IS NOT NULL DROP TABLE #fr;
;WITH f AS (SELECT Season, W = MAX(Week) FROM dbo.HS_Rankings WHERE Season < 2026 GROUP BY Season)
SELECT r.Season, Team = r.Home,
       CR = ISNULL(r.Combined_Rating, 0.958 * r.Avg_Of_Avg_Of_Home_Modified_Score + 2.791),
       St = SUBSTRING(RTRIM(r.Home), LEN(RTRIM(r.Home)) - 2, 2)
INTO #fr
FROM dbo.HS_Rankings r JOIN f ON f.Season = r.Season AND f.W = r.Week
WHERE RTRIM(r.Home) LIKE '%([A-Z][A-Z])';
IF OBJECT_ID('tempdb..#top') IS NOT NULL DROP TABLE #top;
SELECT * INTO #top FROM (SELECT *, StRank = ROW_NUMBER() OVER (PARTITION BY St ORDER BY CR DESC) FROM #fr) x
WHERE x.StRank <= 100;
IF OBJECT_ID('tempdb..#cnt') IS NOT NULL DROP TABLE #cnt;
SELECT St, Season, N = COUNT(*), BestRank = MIN(StRank) INTO #cnt FROM #top GROUP BY St, Season;
-- 1: flagged seasons: >= 4 of the state's top 100 and at least 3x the busiest of the 3 seasons either side
SELECT c.St, c.Season, TeamsInTop100 = c.N, c.BestRank,
       NeighbourMax = ISNULL((SELECT MAX(n.N) FROM #cnt n WHERE n.St = c.St AND n.Season BETWEEN c.Season - 3 AND c.Season + 3 AND n.Season <> c.Season), 0),
       Teams = STUFF((SELECT '; ' + CONCAT('#', t.StRank, ' ', LEFT(t.Team, LEN(t.Team) - 5), ' ', CAST(t.CR AS decimal(6,1)))
                      FROM #top t WHERE t.St = c.St AND t.Season = c.Season ORDER BY t.StRank FOR XML PATH('')), 1, 2, '')
FROM #cnt c
WHERE c.N >= 4
  AND c.N >= 3 * ISNULL((SELECT MAX(n.N) FROM #cnt n WHERE n.St = c.St AND n.Season BETWEEN c.Season - 3 AND c.Season + 3 AND n.Season <> c.Season), 0.34)
ORDER BY c.N DESC, c.St, c.Season;
-- 2: the games behind each flagged cluster: every game of a cluster team that season, with the
-- final ratings of both sides and the residual (actual margin - rating gap in points - 1.6 home).
-- Big residuals, out-of-state or rarely-seen opponents and huge scores are the usual culprits.
IF OBJECT_ID('tempdb..#flag') IS NOT NULL DROP TABLE #flag;
SELECT c.St, c.Season INTO #flag FROM #cnt c
WHERE c.N >= 4
  AND c.N >= 3 * ISNULL((SELECT MAX(n.N) FROM #cnt n WHERE n.St = c.St AND n.Season BETWEEN c.Season - 3 AND c.Season + 3 AND n.Season <> c.Season), 0.34);
IF OBJECT_ID('tempdb..#ct') IS NOT NULL DROP TABLE #ct;
SELECT t.St, t.Season, t.Team, t.StRank, t.CR INTO #ct FROM #top t JOIN #flag f ON f.St = t.St AND f.Season = t.Season;
IF OBJECT_ID('tempdb..#cr') IS NOT NULL DROP TABLE #cr;
SELECT fr.Season, fr.Team, fr.CR INTO #cr FROM #fr fr WHERE fr.Season IN (SELECT Season FROM #flag);
SELECT ct.St, ct.Season, ClusterTeam = ct.Team, ct.StRank, TeamCR = CAST(ct.CR AS decimal(6,1)),
       s.[Date], Opponent = CASE WHEN s.Home = ct.Team THEN s.Visitor ELSE s.Home END,
       OppCR = CAST(o.CR AS decimal(6,1)),
       OppGames = (SELECT COUNT(*) FROM dbo.HS_Scores x WHERE x.Season = s.Season
                   AND (x.Home = CASE WHEN s.Home = ct.Team THEN s.Visitor ELSE s.Home END
                     OR x.Visitor = CASE WHEN s.Home = ct.Team THEN s.Visitor ELSE s.Home END)),
       TeamPts = CASE WHEN s.Home = ct.Team THEN s.Home_Score ELSE s.Visitor_Score END,
       OppPts = CASE WHEN s.Home = ct.Team THEN s.Visitor_Score ELSE s.Home_Score END,
       Residual = CAST((CASE WHEN s.Home = ct.Team THEN s.Home_Score - s.Visitor_Score ELSE s.Visitor_Score - s.Home_Score END)
                  - ((ct.CR - o.CR) / 0.958 + CASE WHEN s.Home = ct.Team THEN 1.6 ELSE -1.6 END) AS decimal(6,1)),
       OutOfState = CASE WHEN RIGHT(RTRIM(CASE WHEN s.Home = ct.Team THEN s.Visitor ELSE s.Home END), 4) <> '(' + ct.St + ')' THEN 1 ELSE 0 END,
       Src = LEFT(s.Source, 60), s.ID
FROM #ct ct
JOIN dbo.HS_Scores s ON s.Season = ct.Season AND (s.Home = ct.Team OR s.Visitor = ct.Team)
LEFT JOIN #cr o ON o.Season = s.Season AND o.Team = CASE WHEN s.Home = ct.Team THEN s.Visitor ELSE s.Home END
WHERE s.Home_Score IS NOT NULL AND ISNULL(s.Forfeit, 0) = 0
ORDER BY ct.St, ct.Season, ct.StRank, s.[Date];

-- 2026-12-17: rank state team lists by Adjusted_Rating and skip ineligible team-seasons
-- (needs dbo.HS_TeamSeason_Connectivity, built by compute_connectivity.py)
ALTER PROCEDURE [dbo].[GetTeamsByState]
    @State NVARCHAR(50),
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @SearchTerm NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;

    ;WITH T AS (
        SELECT
            ROW_NUMBER() OVER (ORDER BY C.Adjusted_Rating DESC) AS RowNum,
            R.Home AS Team,
            R.Season,
            CAST(C.Adjusted_Rating AS DECIMAL(18, 3)) AS Adjusted,
            CAST(R.Combined_Rating AS DECIMAL(18, 3)) AS Combined,
            CAST(C.SE AS DECIMAL(18, 1)) AS SE,
            CAST(R.Avg_Of_Avg_Of_Home_Modified_Score AS DECIMAL(18, 3)) AS Margin,
            CAST(R.Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss AS DECIMAL(18, 3)) AS Win_Loss,
            CAST(R.Offense AS DECIMAL(18, 3)) AS Offense,
            CAST(R.Defense AS DECIMAL(18, 3)) AS Defense,
            C.Games AS GamesPlayed,
            tn.ID AS TeamId,
            CASE WHEN tn.Team_Page_URL IS NOT NULL THEN 1 ELSE ISNULL(tn.Has_Team_Page, 0) END AS HasTeamPage,
            tn.Team_Page_URL AS TeamPageUrl
        FROM HS_Rankings R
        INNER JOIN HS_TeamSeason_Connectivity C ON C.Season = R.Season AND C.Team = R.Home AND C.Eligible = 1
        LEFT JOIN HS_Team_Names tn ON R.Home = tn.Team_Name
        WHERE (CASE WHEN RIGHT(R.Home, 6) = '(Ont)' THEN '(Ont)' ELSE RIGHT(R.Home, 4) END) = @State
          AND (@SearchTerm IS NULL OR R.Home LIKE '%' + @SearchTerm + '%')
          AND ((R.Season < 1950 AND C.Games >= 5) OR (R.Season >= 1950 AND C.Games >= 8))
          AND R.Week = 52
    )
    SELECT RowNum AS Rank, Team, Season, Combined, Adjusted, SE, Margin, Win_Loss, Offense, Defense,
           GamesPlayed AS Games_Played, @State AS State, TeamId, HasTeamPage, TeamPageUrl
    FROM T
    WHERE RowNum > @Offset AND RowNum <= (@Offset + @PageSize)
    ORDER BY RowNum;
END

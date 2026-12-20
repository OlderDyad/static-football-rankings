
CREATE PROCEDURE [dbo].[GetTeamsByState]
    @State NVARCHAR(50),
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @SearchTerm NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    DECLARE @Coef_Avg_Modified_Score DECIMAL(18, 5),
            @Coef_Win_Loss DECIMAL(18, 5),
            @Coef_Log_Score DECIMAL(18, 5);
    
    -- Fetch the coefficients from database
    SELECT TOP 1 
        @Coef_Avg_Modified_Score = Avg_Adjusted_Margin_Coef,
        @Coef_Win_Loss = Power_Ranking_Coef_Win_Loss,
        @Coef_Log_Score = Power_Ranking_Coef
    FROM [dbo].[Coefficients]
    ORDER BY ID DESC;
    
    -- Create table variable to store results
    DECLARE @TeamRankings TABLE (
        RowNum INT,
        Team NVARCHAR(255),
        Season INT,
        Combined DECIMAL(18, 3),
        Margin DECIMAL(18, 3),
        Win_Loss DECIMAL(18, 3),
        Offense DECIMAL(18, 3),
        Defense DECIMAL(18, 3),
        GamesPlayed INT,
        TeamId INT,
        HasTeamPage BIT,
        TeamPageUrl NVARCHAR(500)
    );
    
    -- Insert into table variable using CTEs
    WITH GameStats AS (
        SELECT 
            TeamName AS Team,
            Season,
            COUNT(*) AS GamesPlayed
        FROM (
            -- Union of home and visitor games
            SELECT Home AS TeamName, Season FROM HS_Scores
            WHERE Home IS NOT NULL
            AND Home NOT LIKE '%Frosh%'
            AND Home NOT LIKE '%frosh%'
            AND Home NOT LIKE '%Freshman%'
            AND (CASE 
                WHEN RIGHT(Home, 6) = '(Ont)' THEN '(Ont)'
                ELSE RIGHT(Home, 4)
            END) = @State
            
            UNION ALL
            
            SELECT Visitor AS TeamName, Season FROM HS_Scores
            WHERE Visitor IS NOT NULL
            AND Visitor NOT LIKE '%Frosh%'
            AND Visitor NOT LIKE '%frosh%'
            AND Visitor NOT LIKE '%Freshman%'
            AND (CASE 
                WHEN RIGHT(Visitor, 6) = '(Ont)' THEN '(Ont)'
                ELSE RIGHT(Visitor, 4)
            END) = @State
        ) AS AllGames
        GROUP BY TeamName, Season
    )
    INSERT INTO @TeamRankings
    SELECT 
        ROW_NUMBER() OVER (ORDER BY
            (R.Avg_Of_Avg_Of_Home_Modified_Score * @Coef_Avg_Modified_Score) +
            (R.Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss * @Coef_Win_Loss) +
            (R.Avg_Of_Avg_Of_Home_Modified_Log_Score * @Coef_Log_Score) DESC) AS RowNum,
        R.Home AS Team,
        R.Season,
        CAST((R.Avg_Of_Avg_Of_Home_Modified_Score * @Coef_Avg_Modified_Score) +
            (R.Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss * @Coef_Win_Loss) +
            (R.Avg_Of_Avg_Of_Home_Modified_Log_Score * @Coef_Log_Score) AS DECIMAL(18, 3)) AS Combined,
        
        -- FIXED: Margin and Win_Loss were swapped!
        CAST(R.Avg_Of_Avg_Of_Home_Modified_Score AS DECIMAL(18, 3)) AS Margin,           -- FIXED!
        CAST(R.Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss AS DECIMAL(18, 3)) AS Win_Loss, -- FIXED!
        
        -- FIXED: Offense and Defense were swapped!
        CAST(R.Offense AS DECIMAL(18, 3)) AS Offense,  -- FIXED!
        CAST(R.Defense AS DECIMAL(18, 3)) AS Defense,  -- FIXED!
        
        G.GamesPlayed,
        
        -- TEAM PAGE LINK FIELDS
        tn.ID as TeamId,
        CASE 
            WHEN tn.Team_Page_URL IS NOT NULL THEN 1
            ELSE ISNULL(tn.Has_Team_Page, 0)
        END as HasTeamPage,
        tn.Team_Page_URL as TeamPageUrl
        
    FROM HS_Rankings R
    INNER JOIN GameStats G 
        ON R.Home = G.Team 
        AND R.Season = G.Season
    LEFT JOIN HS_Team_Names tn ON R.Home = tn.Team_Name
    WHERE (CASE 
            WHEN RIGHT(R.Home, 6) = '(Ont)' THEN '(Ont)'
            ELSE RIGHT(R.Home, 4)
        END) = @State
        AND (@SearchTerm IS NULL OR R.Home LIKE '%' + @SearchTerm + '%')
        AND ((R.Season < 1950 AND G.GamesPlayed >= 5) OR (R.Season >= 1950 AND G.GamesPlayed >= 8))
        AND R.Week = 52;
    
    -- Return paginated results
    SELECT 
        RowNum AS Rank,
        Team,
        Season,
        Combined,
        Margin,
        Win_Loss,
        Offense,
        Defense,
        GamesPlayed AS Games_Played,
        @State AS State,
        TeamId,
        HasTeamPage,
        TeamPageUrl
    FROM @TeamRankings
    WHERE RowNum > @Offset AND RowNum <= (@Offset + @PageSize)
    ORDER BY RowNum;
END


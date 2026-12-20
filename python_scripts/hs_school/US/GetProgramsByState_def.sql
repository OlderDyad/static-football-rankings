
CREATE PROCEDURE [dbo].[GetProgramsByState]
    @State NVARCHAR(50),
    @PageNumber INT = 1,
    @PageSize INT = 100,
    @SearchTerm NVARCHAR(100) = NULL,
    @MinSeasons INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    -- Get coefficients from database
    DECLARE @Coef_Avg_Modified_Score DECIMAL(18, 5),
            @Coef_Win_Loss DECIMAL(18, 5),
            @Coef_Log_Score DECIMAL(18, 5);
              
    SELECT TOP 1 
        @Coef_Avg_Modified_Score = Avg_Adjusted_Margin_Coef,
        @Coef_Win_Loss = Power_Ranking_Coef_Win_Loss,
        @Coef_Log_Score = Power_Ranking_Coef
    FROM [dbo].[Coefficients]
    ORDER BY ID DESC;
    
    DECLARE @ProgramRankings TABLE (
        RowNum INT,
        Program NVARCHAR(255),
        Seasons INT,
        Combined DECIMAL(18, 3),
        Margin DECIMAL(18, 3),
        Win_Loss DECIMAL(18, 3),
        Offense DECIMAL(18, 3),
        Defense DECIMAL(18, 3),
        ProgramId INT,
        HasProgramPage BIT,
        ProgramPageUrl NVARCHAR(500)
    );
    
    INSERT INTO @ProgramRankings
    SELECT
        -- FIXED: Sort by proper Combined rating formula (averaged)
        ROW_NUMBER() OVER (ORDER BY 
            (AVG(R.Avg_Of_Avg_Of_Home_Modified_Score) * @Coef_Avg_Modified_Score) +
            (AVG(R.Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss) * @Coef_Win_Loss) +
            (AVG(R.Avg_Of_Avg_Of_Home_Modified_Log_Score) * @Coef_Log_Score) DESC
        ) AS RowNum,
        
        R.Home AS Program,
        COUNT(DISTINCT R.Season) AS Seasons,
        
        -- FIXED: Combined rating properly calculated with coefficients and Log Score
        CAST((AVG(R.Avg_Of_Avg_Of_Home_Modified_Score) * @Coef_Avg_Modified_Score) +
             (AVG(R.Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss) * @Coef_Win_Loss) +
             (AVG(R.Avg_Of_Avg_Of_Home_Modified_Log_Score) * @Coef_Log_Score) AS DECIMAL(18, 3)) AS Combined,
        
        -- FIXED: Margin from correct column
        CAST(AVG(R.Avg_Of_Avg_Of_Home_Modified_Score) AS DECIMAL(18, 3)) AS Margin,
        
        -- FIXED: Win/Loss already correct
        CAST(AVG(R.Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss) AS DECIMAL(18, 3)) AS Win_Loss,
        
        CAST(AVG(R.Offense) AS DECIMAL(18, 3)) AS Offense,
        CAST(AVG(R.Defense) AS DECIMAL(18, 3)) AS Defense,
        
        -- PROGRAM PAGE LINK FIELDS
        tn.ID as ProgramId,
        CASE 
            WHEN tn.Team_Page_URL IS NOT NULL THEN 1
            ELSE ISNULL(tn.Has_Team_Page, 0)
        END as HasProgramPage,
        tn.Team_Page_URL as ProgramPageUrl
        
    FROM HS_Rankings R
    LEFT JOIN HS_Team_Names tn ON R.Home = tn.Team_Name
    WHERE (CASE
                WHEN RIGHT(R.Home, 6) = '(Ont)' THEN '(Ont)'
                ELSE RIGHT(R.Home, 4)
            END) = @State
      AND (@SearchTerm IS NULL OR R.Home LIKE '%' + @SearchTerm + '%')
      AND R.Week = 52
    GROUP BY R.Home, tn.ID, tn.Has_Team_Page, tn.Team_Page_URL
    HAVING COUNT(DISTINCT R.Season) >= @MinSeasons;
    
    -- Return Results
    SELECT
        RowNum AS Rank,
        Program,
        Seasons,
        Combined,
        Margin,
        Win_Loss,
        Offense,
        Defense,
        @State AS State,
        ProgramId,
        HasProgramPage,
        ProgramPageUrl
    FROM @ProgramRankings
    WHERE RowNum > @Offset AND RowNum <= (@Offset + @PageSize)
    ORDER BY RowNum;
END

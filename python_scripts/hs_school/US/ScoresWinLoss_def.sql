CREATE PROCEDURE [dbo].[ScoresWinLoss]
    @Season INT,
    @Week INT,
    @LeagueType INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ScoresTable VARCHAR(50);
    DECLARE @SQL NVARCHAR(MAX);
    DECLARE @HFA_Margin FLOAT;
    DECLARE @HFA_WinLoss FLOAT;

    -- Get the ScoresTable from LeagueConfig based on LeagueType
    SELECT @ScoresTable = ScoresTable
    FROM dbo.LeagueConfig  -- Correct schema reference
    WHERE LeagueType = @LeagueType;

    -- Fetch the HFA values from the Coefficients table
    SELECT @HFA_Margin = Home_Field_Adv_Margin,
           @HFA_WinLoss = Home_Field_Adv_Win_Loss
    FROM dbo.Coefficients;

    -- Insert the results into the ScoresWinLossResults table
    SET @SQL = N'
    INSERT INTO dbo.ScoresWinLossResults (
        ID, Date, Season, Season_1, Visitor, Visitor_Score,
        Home, Home_Score, Margin, Neutral, Location, Location2,
        Line, Win_Loss, Percent_Margin, Adj_Log_Margin,
        Adjusted_Margin, Adjusted_Margin_Win_Loss, Game,
        Week_1, Week, SeasonHome, SeasonVisitor, Forfeit
    )
    SELECT
        CAST(s.ID AS VARCHAR(36)) AS ID,  -- Convert uniqueidentifier to varchar
        s.Date,
        s.Season,
        s.Season + 1 AS [Season-1],
        s.Visitor,
        s.Visitor_Score,
        s.Home,
        s.Home_Score,
        s.Margin,
        s.Neutral,
        s.Location,
        s.Location2,
        s.Line,
        CASE WHEN s.Margin = 0 THEN 0 ELSE s.Margin / ABS(s.Margin) END AS [Win_Loss],
        1 + ((s.Home_Score + 10) / (s.Home_Score + s.Visitor_Score + 20)) AS [Percent_Margin],
        CASE WHEN ABS(s.Margin) = 0 THEN 0 ELSE LOG(ABS(s.Margin)) * (s.Margin / ABS(s.Margin)) END AS [Adj_Log_Margin],
        CASE WHEN s.Neutral = 0 THEN s.Margin - ' + CAST(@HFA_Margin AS NVARCHAR(10)) + ' ELSE s.Margin END AS [Adjusted_Margin],
        CASE WHEN s.Neutral = 0 THEN
            CASE WHEN s.Margin = 0 THEN 0 ELSE s.Margin / ABS(s.Margin) END - ' + CAST(@HFA_WinLoss AS NVARCHAR(10)) + '
            ELSE CASE WHEN s.Margin = 0 THEN 0 ELSE s.Margin / ABS(s.Margin) END
        END AS [Adjusted_Margin_Win_Loss],
        CONCAT(s.Date, CASE WHEN RTRIM(s.Home) < RTRIM(s.Visitor) THEN RTRIM(s.Home) + RTRIM(s.Visitor) ELSE RTRIM(s.Visitor) + RTRIM(s.Home) END) AS Game,
        CASE WHEN ' + CAST(@Week AS NVARCHAR(10)) + ' >= 50 THEN 49 WHEN ' + CAST(@Week AS NVARCHAR(10)) + ' <= 10 THEN 49 ELSE ' + CAST(@Week AS NVARCHAR(10)) + ' - 1 END AS [Week_1],
        DATEPART(WEEK, s.Date) AS Week,
        CONCAT(s.Season, s.Home) AS SeasonHome,
        CONCAT(s.Season, s.Visitor) AS SeasonVisitor,
        s.Forfeit
    FROM ' + @ScoresTable + ' s
    WHERE s.Season = ' + CAST(@Season AS NVARCHAR(10)) + '
    AND DATEPART(WEEK, s.Date) <= ' + CAST(@Week AS NVARCHAR(10)) + '
    AND (
        s.Forfeit = 0
        OR (
            s.Forfeit IS NULL
            AND NOT (
                s.Season > 1949
                AND (
                    (s.Home_Score = 1 AND s.Visitor_Score = 0) OR
                    (s.Home_Score = 0 AND s.Visitor_Score = 1) OR
                    (s.Home_Score = 2 AND s.Visitor_Score = 0) OR
                    (s.Home_Score = 0 AND s.Visitor_Score = 2)
                )
            )
        )
    );';  -- FIXED 2026-09-20 (revised from the 2026-09-19 fix): was
          -- `AND s.Forfeit <> 1`, then briefly `AND (s.Forfeit <> 1 OR
          -- s.Forfeit IS NULL)`. Now: explicit 0/1 marks are respected as-is,
          -- and NULL (ambiguous/never-evaluated) is resolved by checking the
          -- actual score against the historical 1-0/0-1/2-0/0-2 forfeit
          -- pattern for seasons after 1949 -- see header comment.

    EXEC sp_executesql @SQL;
END;

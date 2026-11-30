
CREATE FUNCTION dbo.Loop_Query_Step_5
(
    @LeagueType VARCHAR(50),
    @Season INT,
    @Week INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        Season, 
        Team AS Home,
        AVG([Margin Performance]) AS [Avg Of Avg Of Home Modified Score],
        AVG([Win Loss Performance]) AS [Avg Of Avg Of Home Modified Score Win-Loss],
        AVG([Log Performance]) AS [Avg Of Avg Of Home Modified Log Score],
        MAX([Margin Performance]) AS [Max Of Avg Of Home Modified Score],
        MIN([Margin Performance]) AS [Min Of Avg Of Home Modified Score],
        AVG([Offense Performance]) AS [AvgOfHome Offense Performance],
        AVG([Defense Performance]) AS [AvgOfHome Defense Performance],
        MAX([Win Loss Performance]) AS [MaxOfHome Win Loss Performance],
        MIN([Win Loss Performance]) AS [MinOfHome Win Loss Performance],
        MAX(ISNULL([Win Points], 0)) AS [MaxOfWin Points],
        MIN(ISNULL([Loss Points], 0)) AS [MinOfLoss Points],
        CASE 
            WHEN MAX(ISNULL([Win Points], 0)) = 0 THEN MIN(ISNULL([Loss Points], 0))
            WHEN MIN(ISNULL([Loss Points], 0)) = 0 THEN MAX(ISNULL([Win Points], 0))
            ELSE (MAX(ISNULL([Win Points], 0)) + MIN(ISNULL([Loss Points], 0))) / 2 
        END AS [Best-Worst Win-Loss]
    FROM dbo.Loop_Query_Step_4(@LeagueType, @Season, @Week)
    GROUP BY Season, Team
)

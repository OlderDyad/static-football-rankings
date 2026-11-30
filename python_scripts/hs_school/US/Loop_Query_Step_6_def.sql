CREATE   FUNCTION dbo.Loop_Query_Step_6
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
        Home, 
        [Avg Of Avg Of Home Modified Score] AS Avg_Of_Avg_Of_Home_Modified_Score, 
        [Avg Of Avg Of Home Modified Score Win-Loss] AS Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss,
        [Avg Of Avg Of Home Modified Log Score] AS Avg_Of_Avg_Of_Home_Modified_Log_Score, 
        ([Max Of Avg Of Home Modified Score] + [Min Of Avg Of Home Modified Score]) / 2 AS Max_Min_Margin,
        [Max Of Avg Of Home Modified Score] AS Max_Performance, 
        [Min Of Avg Of Home Modified Score] AS Min_Performance, 
        [AvgOfHome Offense Performance] AS Offense, 
        [AvgOfHome Defense Performance] AS Defense, 
        [Best-Worst Win-Loss] AS Best_Worst_Win_Loss, 
        @Week AS Week, 
        CAST(Season AS VARCHAR(10)) + Home AS SeasonHome
    FROM dbo.Loop_Query_Step_5(@LeagueType, @Season, @Week)
)

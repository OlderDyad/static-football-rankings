SET NOCOUNT ON;
SELECT TOP 3 Season, Home, Combined_Rating, Avg_Of_Avg_Of_Home_Modified_Score, Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss, Avg_Of_Avg_Of_Home_Modified_Log_Score, Offense, Defense
FROM dbo.HS_Rankings WHERE Home = 'Odessa Permian (TX)' AND Week = 52 ORDER BY Season DESC;
SELECT * FROM dbo.Coefficients;
SELECT Def = OBJECT_DEFINITION(OBJECT_ID('dbo.GetTeamsByState'));

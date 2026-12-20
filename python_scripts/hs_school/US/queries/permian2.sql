SET NOCOUNT ON;
SELECT Season, M = CAST(Avg_Of_Avg_Of_Home_Modified_Score AS decimal(8,2)), WL = CAST(Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss AS decimal(8,2)), O = CAST(Offense AS decimal(8,2)), D = CAST(Defense AS decimal(8,2)), CR = CAST(Combined_Rating AS decimal(8,2))
FROM dbo.HS_Rankings WHERE Home = 'Odessa Permian (TX)' AND Week = 52 ORDER BY Season;
SELECT N = COUNT(*), M = AVG(Avg_Of_Avg_Of_Home_Modified_Score), WL = AVG(Avg_Of_Avg_Of_Home_Modified_Score_Win_Loss), O = AVG(Offense), D = AVG(Defense)
FROM dbo.HS_Rankings WHERE Home = 'Odessa Permian (TX)' AND Week = 52;

SET NOCOUNT ON;
SELECT Season, Team = RTRIM(Home), CR = CAST(Combined_Rating AS decimal(7,2)) FROM dbo.HS_Rankings WHERE Week = 52 AND Combined_Rating >= 30;

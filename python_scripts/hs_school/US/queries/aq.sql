SET NOCOUNT ON;
SELECT Team_Name FROM dbo.HS_Team_Names WHERE Team_Name LIKE 'Hagerstown%James%' OR Team_Name LIKE '%Fort Lauderdale St. Thomas%';
SELECT TOP 3 Season, Home, Visitor FROM dbo.HS_Scores WHERE Season = 2026 AND (Home LIKE 'Fort Lauderdale St. Thomas%' OR Visitor LIKE 'Fort Lauderdale St. Thomas%');

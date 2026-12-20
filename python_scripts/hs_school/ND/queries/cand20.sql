SET NOCOUNT ON;
SELECT Team_Name FROM dbo.HS_Team_Names WHERE Team_Name LIKE 'Garrison%(ND)' OR Team_Name LIKE '%Max%(ND)' OR Team_Name LIKE 'Velva%(ND)' OR Team_Name LIKE 'Trenton%(ND)' OR Team_Name LIKE 'Milbank%' OR Team_Name LIKE 'Wahpeton%';

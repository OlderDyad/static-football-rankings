SET NOCOUNT ON;
SELECT Team_Name, State, City FROM dbo.HS_Team_Names WHERE Team_Name LIKE '%Out-of-Door%' OR Team_Name LIKE '%Out of Door%' OR Team_Name LIKE '%Dixie Hollins%' OR Team_Name LIKE '%(PR)' OR Team_Name LIKE '%(UK)%' OR Team_Name LIKE '%England%' OR Team_Name LIKE '%London%' OR Team_Name LIKE '%Spain%';
SELECT c.name, c.is_nullable, t = TYPE_NAME(c.user_type_id), dflt = OBJECT_DEFINITION(c.default_object_id) FROM sys.columns c WHERE c.object_id = OBJECT_ID('dbo.HS_Team_Names') AND c.is_nullable = 0;
SELECT TOP 3 Team_Name, State, City, ID FROM dbo.HS_Team_Names WHERE Team_Name LIKE 'Bradenton IMG%';

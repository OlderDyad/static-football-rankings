SET NOCOUNT ON;
SELECT Team_Name, ID FROM dbo.HS_Team_Names WHERE Team_Name IN ('Allen (TX)','Carrollton (GA)');
SELECT Def = OBJECT_DEFINITION(OBJECT_ID('dbo.Get_McKnight_National_Champions'));

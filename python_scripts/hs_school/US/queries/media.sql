SET NOCOUNT ON;
SELECT TOP 6 * FROM dbo.Media_National_Champions ORDER BY 1 DESC;
SELECT c.name FROM sys.columns c WHERE c.object_id = OBJECT_ID('dbo.Media_National_Champions');
SELECT * FROM dbo.Media_Source_Legend;

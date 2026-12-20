SET NOCOUNT ON;
SELECT Season, Src = LEFT(ISNULL(Source,''), 22), Neutral = ISNULL(CAST(Neutral AS varchar(5)), 'NULL'), Games = COUNT(*), MinAdded = MIN(Date_Added), MaxAdded = MAX(Date_Added)
FROM dbo.HS_Scores WHERE Season IN (2024, 2025, 2026) GROUP BY Season, LEFT(ISNULL(Source,''), 22), Neutral HAVING COUNT(*) > 200 ORDER BY Season, Games DESC;
SELECT c.name, t = TYPE_NAME(c.user_type_id) FROM sys.columns c WHERE c.object_id = OBJECT_ID('dbo.games_raw');
SELECT b.batch_id, b.batch_name, b.created_date, RawRows = (SELECT COUNT(*) FROM dbo.games_raw r WHERE r.batch_id = b.batch_id) FROM dbo.scraping_batches b ORDER BY b.batch_id;
SELECT N = 'FinalizeMaxPrepsData', Def = OBJECT_DEFINITION(OBJECT_ID('dbo.FinalizeMaxPrepsData'));

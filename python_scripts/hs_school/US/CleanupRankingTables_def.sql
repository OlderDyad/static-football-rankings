-- 3. Create cleanup procedure
CREATE   PROCEDURE [dbo].[CleanupRankingTables]
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Truncate staging tables
    TRUNCATE TABLE [143_Quality_Scores_Union_Query_DB];
    TRUNCATE TABLE [153_Quality_Scores_Union_Query_DB];
    TRUNCATE TABLE [163_Quality_Scores_Union_Query_DB];
    
    -- Force cleanup
    CHECKPOINT;
    DBCC FREEPROCCACHE; -- Clear procedure cache
    DBCC DROPCLEANBUFFERS; -- Clear buffer cache
END;

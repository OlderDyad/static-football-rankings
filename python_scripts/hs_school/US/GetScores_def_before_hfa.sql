
CREATE FUNCTION dbo.GetScores  
(  
    @LeagueType VARCHAR(50),  
    @Season INT,  
    @Week INT  
)  
RETURNS TABLE  
AS  
RETURN  
(  
    SELECT s.*,  
           CASE WHEN s.Margin = 0 THEN 0 ELSE s.Margin / ABS(s.Margin) END AS [Win-Loss],  
           1 + ((s.Home_Score + 10.0) / (s.Home_Score + s.Visitor_Score + 20.0)) AS [Percent Margin],  
           CASE WHEN ABS(s.Margin) = 0 THEN 0 ELSE LOG(ABS(s.Margin)) * (s.Margin / ABS(s.Margin)) END AS [Adj Log Margin],  
           s.Margin AS [Adjusted Margin],  
           CASE WHEN s.Margin = 0 THEN 0 ELSE s.Margin / ABS(s.Margin) END AS [Adjusted Margin Win-Loss],  
           DATEPART(WEEK, s.Date) AS Week,  
           s.Home_Score - (2.75/2) AS [Adj Home Score],  
           s.Visitor_Score + (2.75/2) AS [Adj Visitor Score]  
    FROM (  
        SELECT ScoresTable  
        FROM LeagueConfig  
        WHERE LeagueType = @LeagueType  
    ) l  
    CROSS APPLY (  
        SELECT 
            [Date], Season, Home, Visitor, Neutral, Location, Location2, 
            CAST(Line AS INT) as Line,
            Future_Game, Source, Date_Added, 
            CAST(OT AS INT) as OT,
            Forfeit, ID, Visitor_Score, Home_Score, Margin, 
            NULL as BatchID, 
            CAST(Access_ID AS VARCHAR(255)) as Access_ID
        FROM pScores 
        WHERE Season = @Season AND DATEPART(WEEK, [Date]) <= @Week AND @LeagueType = '4'
        
        UNION ALL
        
        SELECT 
            [Date], Season, Home, Visitor, Neutral, Location, Location2, Line,
            Future_Game, Source, Date_Added, OT, Forfeit, ID, Visitor_Score,
            Home_Score, Margin, BatchID, Access_ID
        FROM HS_Scores
        WHERE Season = @Season AND DATEPART(WEEK, [Date]) <= @Week AND @LeagueType = '1'
        
        UNION ALL
        
        SELECT 
            [Date], Season, Home, Visitor, Neutral, Location, Location2, Line,
            Future_Game, Source, Date_Added, OT, Forfeit, ID, Visitor_Score,
            Home_Score, Margin, NULL as BatchID, 
            CAST(Access_ID AS VARCHAR(255)) as Access_ID
        FROM College_Scores
        WHERE Season = @Season AND DATEPART(WEEK, [Date]) <= @Week AND @LeagueType = '2'
        
        UNION ALL
        
        SELECT 
            [Date], Season, Home, Visitor, Neutral, Location, Location2, Line,
            Future_Game, Source, Date_Added, OT, Forfeit, ID, Visitor_Score,
            Home_Score, Margin, NULL as BatchID, 
            CAST(Access_ID AS VARCHAR(255)) as Access_ID
        FROM NFL_Scores
        WHERE Season = @Season AND DATEPART(WEEK, [Date]) <= @Week AND @LeagueType = '3'
    ) s  
);

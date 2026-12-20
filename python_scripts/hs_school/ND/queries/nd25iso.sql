SET NOCOUNT ON;
SELECT Season, Team, Games, Comp_Size, Network FROM dbo.HS_TeamSeason_Connectivity WHERE Team LIKE '%(ND)' AND Season IN (2025, 2026) AND Network <> 'Main' ORDER BY Season, Comp_Size, Team;

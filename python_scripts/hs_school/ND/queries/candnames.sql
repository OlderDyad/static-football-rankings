SET NOCOUNT ON;
SELECT x.k, t.Team_Name, G24 = (SELECT COUNT(*) FROM dbo.HS_Scores s WHERE s.Season BETWEEN 2021 AND 2026 AND (s.Home = t.Team_Name OR s.Visitor = t.Team_Name))
FROM (VALUES ('Velva'),('West Fargo'),('Mayville'),('Bottineau'),('Oak Grove'),('Kidder'),('Maple River'),('New Rockford'),('Hettinger County'),('Linton'),('North Prairie'),('Benson County'),('Griggs'),('Parshall'),('Ellendale'),('Park River'),('Devils Lake'),('Carrington'),('Mandaree'),('Drake')) x(k)
JOIN dbo.HS_Team_Names t ON t.Team_Name LIKE '%' + x.k + '%' AND t.Team_Name LIKE '%(ND)'
ORDER BY x.k, G24 DESC;

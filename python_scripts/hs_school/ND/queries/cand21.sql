SET NOCOUNT ON;
SELECT x.k, t.Team_Name, G = (SELECT COUNT(*) FROM dbo.HS_Scores s WHERE s.Season BETWEEN 2019 AND 2026 AND (s.Home = t.Team_Name OR s.Visitor = t.Team_Name))
FROM (VALUES ('Hettinger'),('North Star'),('Grafton'),('Finley'),('Maple Valley'),('Velva-Sawyer'),('Parshall'),('Eagle Butte'),('Takini'),('Wolf Point'),('Enderlin'),('Mott')) x(k)
JOIN dbo.HS_Team_Names t ON t.Team_Name LIKE '%' + x.k + '%' AND (t.Team_Name LIKE '%(ND)' OR t.Team_Name LIKE '%(SD)' OR t.Team_Name LIKE '%(MT)')
ORDER BY x.k, G DESC;

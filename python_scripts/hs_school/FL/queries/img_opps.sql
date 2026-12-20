SET NOCOUNT ON;
SELECT Team_Name FROM dbo.HS_Team_Names WHERE Team_Name LIKE '%Zarephath%' OR Team_Name LIKE '%SmartEn%' OR Team_Name LIKE '%NFEI%' OR Team_Name LIKE '%St. James%Performance%' OR Team_Name LIKE '%James Performance%'
 OR Team_Name LIKE '%Puerto Rico%' OR Team_Name LIKE '%ODA%' OR Team_Name LIKE '%Hollins%' OR Team_Name LIKE '%Southwest Florida Christian%' OR Team_Name LIKE '%Cornerstone Charter%'
 OR Team_Name LIKE '%NFL Academy%' OR Team_Name LIKE '%Ocala%Dream%' OR Team_Name LIKE '%Oak Hill%' OR Team_Name LIKE '%Bonita Springs%' ;

SET NOCOUNT ON;
SELECT m.URL, m.ProperName, m.Team_ID, tn.ID FROM dbo.URL_ProperName_Mapping m LEFT JOIN dbo.HS_Team_Names tn ON tn.Team_Name = m.ProperName
WHERE m.URL LIKE '%st-thomas-aquinas%' OR m.URL LIKE '%north-shore-mustangs%' OR m.URL LIKE '%st-frances%' OR m.URL LIKE '%st-james%' OR m.ProperName LIKE '%Aquinas (FL)%' OR m.ProperName LIKE '%North Shore (TX)%' OR m.ProperName LIKE '%St. Frances%' OR m.ProperName LIKE '%James Performance%';
SELECT Team_Name, ID FROM dbo.HS_Team_Names WHERE Team_Name IN ('Fort Lauderdale St. Thomas Aquinas (FL)','Houston Galena Park North Shore (TX)','Baltimore St. Frances Academy (MD)','Springfield The St. James Performance Academy Strivers (VA)');

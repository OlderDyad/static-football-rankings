SET NOCOUNT ON;
SELECT Team_Name FROM dbo.HS_Team_Names WHERE (Team_Name LIKE 'Grafton%(ND)' OR Team_Name LIKE 'Strasburg%(ND)' OR Team_Name LIKE 'Milnor%(ND)' OR Team_Name LIKE '%Lakota%(ND)' OR Team_Name LIKE 'New Salem%(ND)'
 OR Team_Name LIKE '%North Shore%(ND)' OR Team_Name LIKE '%Trinity Christian%(ND)' OR Team_Name LIKE '%Tri-County%(ND)' OR Team_Name LIKE 'Drake%(ND)' OR Team_Name LIKE 'Killdeer%(ND)' OR Team_Name LIKE 'Drayton%(ND)' OR Team_Name LIKE 'Langdon%(ND)' OR Team_Name LIKE 'Watford%(ND)');

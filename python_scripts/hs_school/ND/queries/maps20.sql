SET NOCOUNT ON;
SELECT URL, ProperName FROM dbo.URL_ProperName_Mapping WHERE URL IN ('https://www.maxpreps.com/nd/velva/velva-aggies/football/schedule/','https://www.maxpreps.com/nd/minot/south-prairie-royals/football/schedule/','https://www.maxpreps.com/nd/garrison/garrison-max-troopers/football/schedule/','https://www.maxpreps.com/nd/trenton/trenton-tigers/football/schedule/');
SELECT b.batch_id, b.season_slug, b.status FROM dbo.scraping_batches b WHERE b.batch_id >= 57;

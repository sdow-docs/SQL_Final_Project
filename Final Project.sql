/* I love pop, rock, and alternative rock. 
 I want to limit my queries to those genre types so first I need to find out what genres and bands are in this database.*/

SELECT DISTINCT
	g.Name AS genre_type,
	ar.Name AS artist_name
FROM Artist AS ar
	JOIN Album AS a 
		ON ar.ArtistId = a.ArtistId  
	JOIN Track AS t 
		ON a.AlbumId = t.AlbumId 
	JOIN Genre AS g 
		ON t.GenreId  = g.GenreId  
ORDER BY genre_type, artist_name;

/* From this output I found some of the bands I like. I noticed that some artists are listed in multiple genres.
There is also an Alternative and an Alternative & Punk. There is one artist listed in the Rock And Roll genre, but I do not know that band 
so I will not use Rock And Roll, only Rock in my queries.*/

/* Theres are the artists I want to use: Audioslave, Cake, The Clash, R.E.M, Green Day, Smashing Pumpkins, The Police, Foo Fighters, U2. 
R.E.M. also has a second listing with additional information in the artist name. */


/*How well did my favority genres did in sales year over year? 
 As genre has Alternative and Alternative & Punk, I need to use LIKE for Alternative */

WITH annual_sales AS (
    SELECT
        STRFTIME('%Y', i.InvoiceDate) AS sales_year,
        (g.Name) AS genre_type,
        SUM(il.Quantity) AS tracks_sold,
        ROUND(SUM(il.UnitPrice * il.Quantity), 2) AS total_sales
    FROM Invoice AS i
    	JOIN InvoiceLine AS il
      	  ON i.InvoiceId = il.InvoiceId
    	JOIN Track AS t
       	 ON il.TrackId = t.TrackId
   		JOIN Genre AS g
      	  ON t.GenreId = g.GenreId
    WHERE g.Name IN ('Pop','Rock') OR g.name LIKE 'Alternative%'
    GROUP BY sales_year, genre_type 
),
previous_sales AS (
    SELECT *,
        LAG(total_sales) OVER (
            PARTITION BY genre_type
            ORDER BY sales_year
        ) AS previous_year_sales
    FROM annual_sales
)
SELECT *,
    ROUND(total_sales - previous_year_sales, 2) AS sales_change,
    ROUND(
        100.0 * (total_sales - previous_year_sales)
        / NULLIF(previous_year_sales, 0), 2
    ) AS yoy_pct_change
FROM previous_sales
ORDER BY genre_type, sales_year;



/* Which of my artists have the largest music collections available in the store?
 As R.E.M. also has a R.E.M. Feat. I need to use LIKE for R.E.M.*/

SELECT 
	ar.Name AS artist_name,
	COUNT(DISTINCT a. AlbumId) As total_albums,
	COUNT(t.TrackId) AS total_tracks,
	ROUND(AVG(t.Milliseconds) / 60000.0, 2) AS avg_track_minutes,
	ROUND(SUM(t.Milliseconds) / 3600000.0, 2) AS total_music_hours
FROM Artist AS ar 
	JOIN Album AS a 
		ON ar.ArtistId = a.ArtistId 
	JOIN Track AS t 
		ON a.AlbumId = t.AlbumId 
WHERE ar.Name IN (
	'Audioslave', 
	'Cake', 
	'The Clash', 
	'Green Day', 
	'Smashing Pumpkins', 
	'The Police', 
	'Foo Fighters',
	'U2' )
	OR ar.name LIKE 'R.E.M%'
GROUP BY ar.ArtistId, ar.Name 
ORDER BY total_tracks DESC;


/* Which albums generate the highest revenue per genre for my selected artist? */


WITH artist_sales AS (
    SELECT
        ar.Name AS artist_name,
        g.Name AS genre_type,
        SUM(COALESCE(il.Quantity, 0)) AS tracks_sold,
        SUM(COALESCE(il.UnitPrice * il.Quantity, 0)) AS total_sales
    FROM Artist AS ar
    	JOIN Album AS a
         ON ar.ArtistId = a.ArtistId
    	JOIN Track AS t
      	  ON a.AlbumId = t.AlbumId
    	JOIN Genre AS g
    	  ON t.GenreId = g.GenreId
   		LEFT JOIN InvoiceLine AS il
      	  ON t.TrackId = il.TrackId
    WHERE (g.Name IN ('Pop','Rock') OR g.name LIKE 'Alternative%')
    GROUP BY ar.ArtistId, g.GenreId
),
genre_average AS (
    SELECT *,
        AVG(total_sales) OVER (
            PARTITION BY genre_type
        ) AS avg_genre_sales
    FROM artist_sales
)
SELECT
    artist_name,
    genre_type,
    tracks_sold,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(avg_genre_sales, 2) AS avg_genre_sales,
    ROUND(total_sales - avg_genre_sales, 2) AS above_average,
    ROUND(
        100.0 * (total_sales - avg_genre_sales)
        / NULLIF(avg_genre_sales, 0), 2
    ) AS pct_above_average
FROM genre_average
WHERE total_sales > avg_genre_sales
ORDER BY genre_type, pct_above_average DESC;


WITH album_sales AS (
    SELECT
        ar.Name AS artist_name,
        a.Title AS album_title,
        g.Name AS genre_type,
        SUM(il.Quantity) AS tracks_sold,
        ROUND(SUM(il.UnitPrice * il.Quantity), 2) AS total_revenue
    FROM Artist AS ar
    	JOIN Album AS a
     	   ON ar.ArtistId = a.ArtistId
    	JOIN Track AS t
        	ON a.AlbumId = t.AlbumId
   		JOIN Genre AS g
        	ON t.GenreId = g.GenreId
    	JOIN InvoiceLine AS il
       	 ON t.TrackId = il.TrackId
    WHERE  (g.Name IN ('Pop','Rock') OR g.name LIKE 'Alternative%')
    AND (ar.Name IN (
        'Audioslave',
        'Cake',
        'The Clash',
        'Green Day',
        'Smashing Pumpkins',
        'The Police',
        'Foo Fighters',
        'U2'
    )
    OR ar.Name LIKE 'R.E.M%')
    GROUP BY ar.ArtistId, a.AlbumId, g.GenreId
),
ranked_albums AS (
    SELECT *,
        DENSE_RANK() OVER (
            PARTITION BY genre_type
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM album_sales
)
SELECT *
FROM ranked_albums
ORDER BY genre_type, revenue_rank, album_title;


/* Which countries purchase the most from my selected generes and how much revenue do they generate? */

SELECT
    i.BillingCountry AS country,
    COUNT(DISTINCT i.CustomerId) AS customer_count,
    SUM(il.Quantity) AS tracks_sold,
    ROUND(SUM(il.UnitPrice * il.Quantity), 2) AS total_revenue
FROM Invoice AS i
	JOIN InvoiceLine AS il
  	  ON i.InvoiceId = il.InvoiceId
	JOIN Track AS t
   	 ON il.TrackId = t.TrackId
	JOIN Genre AS g
  	  ON t.GenreId = g.GenreId
WHERE g.Name IN ('Pop','Rock') OR g.name LIKE 'Alternative%'
GROUP BY i.BillingCountry
ORDER BY total_revenue DESC;



	
	
	
	
	
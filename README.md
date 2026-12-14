# SQL_Final_Project
Final Project for Data Analysis - SQL Fundamentals class

I used the chinook-data database from an earlier assignment in this course. This is a popular sample database that models a digital media and music store it has tables for the music (album, tracks, genre) as well as revenue and country information. For this project I want to investigate the artists and genres and how they relate to popularity, revenue, and length of play.

As I love pop, rock, and alternative rock, I want to limit my queries to those genre types so first I needed to find out what genres and bands are in this database. To do this, I used: 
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

As I was not sure what genres they had, I then manually looked through the output. I noticed the different genres and found some of the artists that I like. I noticed that some artists are listed in multiple genres. There is also an Alternative and an Alternative & Punk genre. There is one artist listed in the Rock And Roll genre, but I do not know that band so I will not use Rock And Roll, only Rock in my queries. The genres I will use going forward are 'Alternative', 'Alternative & Punk', 'Pop', and 'Rock'.  The artists I will be using going forward are 'Audioslave', 'Cake', 'The Clash', 'R.E.M.', 'Green Day', 'Smashing Pumpkins', 'The Police', 'Foo Fighters', 'U2'. R.E.M. also has a second listing with additional information in the artist name. When specifying specific gerne, I will use g.Name LIKE 'Alternative%' and a.Name LIKE 'R.E.M%' to capture both Alternative and both R.E.M. values.

The second thing I wanted to analyze was how well did my favorite genres did in sales year over year. This query calculated track sales, total sales, previous year sales, sales change, and year over year percent of sales change. Obviously the first year listed would not have anything in the previous years sales and following columns. I was pleasantly surprised to see that Alternative & Punk genre in this database showed higher sales then Pop or Rock. See my SQL file for the query parameters.

The third thing I wanted to know was which of my favorite artists have the largest music collections available in the store. I wanted to know not only how many albums and tracks, but by play length (average track length in minutes and total hours of played tracks. For me, it was no surprise that this database listed the most for U2. See my SQL file for the query parameters.

The fourth thing I wanted to know was which albums generated the highest revenue per genre for my selected artists? I also wanted to rank them by genre type. The International Hits album by Green Day was rank one for Alternative & Punk. See my SQL file for the query parameters.

Given that this database has artists from different countries, I was curious on how the genre sales did by country. In this query I referenced the number of customers, the number of tracks sold and the total revenue and grouped them by country. See my SQL file for the query parameters.

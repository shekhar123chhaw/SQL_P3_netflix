-- NETFLIX PROJECT
CREATE TABLE netflix(
show_id	varchar(10) ,
type varchar(10),
title varchar(150)	,
director varchar(210),
casts  varchar(1000),
country  varchar(150),
date_added   varchar(50) ,
release_year	int,
rating	 varchar(10) , 
duration  varchar(20),
listed_in  varchar(100),
description  varchar(250)
);

SELECT * FROM netflix;

--1. Count the number of Movies vs TV Shows

SELECT type , count(type)
FROM netflix
group by type;

--2. Find the most common rating for movies and TV shows

SELECT type , rating 
FROM	(SELECT rating ,type, COUNT(rating) , rank() over (partition by type order by COUNT(rating) desc) as ratings
		FROM netflix
		group by rating , type
		) as aa
WHERE ratings=1;

--3. List all movies released in a specific year (e.g., 2020)

SELECT title
FROM netflix
WHERE release_year =2000 AND type ='Movie'

--4. Find the top 5 countries with the most content on Netflix

SELECT LTRIM(UNNEST(STRING_TO_ARRAY(country, ','))) as country , count(*)
FROM netflix
GROUP by 1
ORDER BY 2 DESC
LIMIT 5;

-- 5. Identify the longest movie

SELECT title ,  max(SPLIT_PART(duration, ' ', 1)::INT)
FROM netflix
where type ='Movie' and duration is not null
group by title
order by 2 desc
limit 1;


-- 6. Find content added in the last 6 years


SELECT*
FROM netflix
WHERE TO_DATE(date_added, 'Month DD, YYYY') >= CURRENT_DATE - INTERVAL '6 years';

-- 7. Find all the movies/TV shows by director 'Rajiv Chilaka'!

SELECT *
FROM netflix
WHERE director like '%Rajiv Chilaka%';


-- 8. List all TV shows with more than 5 seasons

select title , duration
from netflix
where type ='TV Show' and split_part(duration ,' ',1)::int  >=5

-- 9. Count the number of content items in each genre


SELECT UNNEST(STRING_TO_ARRAY(listed_in, ',')) as genre,COUNT(*) as total_content
FROM netflix
GROUP BY 1

-- 10. Find each year and the average numbers of content release by India on netflix. 
-- return top 5 year with highest avg content release !


SELECT 
	country,
	release_year,
	COUNT(show_id) as total_release,
	ROUND(
		COUNT(show_id)::numeric/
								(SELECT COUNT(show_id) FROM netflix WHERE country = 'India')::numeric * 100 ,2) as avg_release
FROM netflix
WHERE country = 'India' 
GROUP BY country, 2
ORDER BY avg_release DESC 
LIMIT 5

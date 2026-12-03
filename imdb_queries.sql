-- PRSQL-01 IMDB Movies: draft queries
-- Database: project_movie_database
-- Column names are taken from the brief (director_id, release_date, etc.).
-- If a query errors with "unknown column", run SHOW COLUMNS FROM movies; and fix the name.
-- Join rule: movies.director_id = directors.id (no need to alter the tables).

USE project_movie_database;

-- Checks (run first, screenshot for the report)
SHOW COLUMNS FROM movies;
SHOW COLUMNS FROM directors;
SELECT COUNT(*) AS movie_rows FROM movies;
SELECT COUNT(*) AS director_rows FROM directors;
SELECT COUNT(*) AS zero_budget_rows FROM movies WHERE budget = 0;
SELECT COUNT(*) AS zero_revenue_rows FROM movies WHERE revenue = 0;

-- a) All data about movies
SELECT * FROM movies;

-- b) All data about directors
SELECT * FROM directors;

-- c) How many movies are present
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT uid) AS distinct_movies FROM movies;

-- d) James Cameron, Luc Besson, John Woo
SELECT * FROM directors WHERE name IN ('James Cameron', 'Luc Besson', 'John Woo');

-- e) Directors whose name starts with S
SELECT * FROM directors WHERE name LIKE 'S%';

-- f) Count of female directors (gender 1 = female)
SELECT COUNT(*) AS female_directors FROM directors WHERE gender = 1;

-- g) First 10 female directors (assumption: ordered by id)
SELECT * FROM directors WHERE gender = 1 ORDER BY id LIMIT 10;

-- h) 3 most popular movies
SELECT title, popularity FROM movies ORDER BY popularity DESC LIMIT 3;

-- i) 3 most bankable movies (bankable = revenue - budget; rows with zero budget or revenue excluded)
SELECT title, budget, revenue, (revenue - budget) AS profit
FROM movies
WHERE budget > 0 AND revenue > 0
ORDER BY profit DESC
LIMIT 3;

-- j) Highest average vote since 1 Jan 2000
-- If release_date is stored as text, use STR_TO_DATE(release_date, '%Y-%m-%d') >= '2000-01-01'
SELECT title, vote_average, vote_count, release_date
FROM movies
WHERE release_date >= '2000-01-01'
ORDER BY vote_average DESC, vote_count DESC
LIMIT 5;
-- Optional version with a minimum of 100 votes to avoid tiny samples:
-- SELECT title, vote_average, vote_count FROM movies
-- WHERE release_date >= '2000-01-01' AND vote_count >= 100
-- ORDER BY vote_average DESC LIMIT 5;

-- k) Movies directed by Brenda Chapman
SELECT m.title, m.release_date
FROM movies m
JOIN directors d ON m.director_id = d.id
WHERE d.name = 'Brenda Chapman';

-- l) Director with the most movies (top 5 shown to expose ties)
SELECT d.name, COUNT(*) AS movie_count
FROM movies m
JOIN directors d ON m.director_id = d.id
GROUP BY d.id, d.name
ORDER BY movie_count DESC
LIMIT 5;

-- m) Most bankable director (total profit, with the number of movies behind it)
SELECT d.name, COUNT(*) AS movies_counted, SUM(m.revenue - m.budget) AS total_profit
FROM movies m
JOIN directors d ON m.director_id = d.id
WHERE m.budget > 0 AND m.revenue > 0
GROUP BY d.id, d.name
ORDER BY total_profit DESC
LIMIT 5;

-- Extra validation checks (used in the report)
-- Join test: every movie should match a director (result 47)
SELECT COUNT(*) AS movies_matched_to_director
FROM movies m JOIN directors d ON m.director_id = d.id;

-- Movies without a director (result 0)
SELECT COUNT(*) AS movies_without_director FROM movies WHERE director_id = 0;

-- k) confirmation: Brenda Chapman (id 4801) has no movies (0 rows)
SELECT * FROM movies WHERE director_id = 4801;

-- Number of distinct directors who have movies (result 36)
SELECT COUNT(DISTINCT director_id) AS directors_with_movies FROM movies;

-- Merge of the two tables (CREATE VIEW is denied for the shared login: Error 1142),
-- so the merge is produced as a JOIN query. directors.id is kept as id, movies.id is left out.
SELECT d.id, d.name, d.gender, d.department,
       m.original_title, m.budget, m.popularity, m.release_date, m.revenue,
       m.title, m.vote_average, m.vote_count, m.overview, m.tagline,
       m.uid AS movie_uid
FROM movies m
JOIN directors d ON m.director_id = d.id;

-- i) second reading: bankable by revenue only (Avatar, Titanic, The Avengers)
SELECT title, budget, revenue FROM movies ORDER BY revenue DESC LIMIT 3;

-- m) second reading: bankable director by total revenue (James Cameron first)
SELECT d.name, COUNT(*) AS movies_counted, SUM(m.revenue) AS total_revenue
FROM movies m JOIN directors d ON m.director_id = d.id
GROUP BY d.id, d.name
ORDER BY total_revenue DESC LIMIT 5;

\set ON_ERROR_STOP on
\set COUNT :COUNT

WITH params AS (
	SELECT 
		ARRAY['Liam','Noah','Oliver','Elijah','James','William','Benjamin','Lucas','Henry','Alexander',
		      'Olivia','Emma','Charlotte','Amelia','Ava','Sophia','Isabella','Mia','Evelyn','Harper']::text[] AS first_names,
		ARRAY['Smith','Johnson','Williams','Brown','Jones','Garcia','Miller','Davis','Rodriguez','Martinez',
		      'Hernandez','Lopez','Gonzalez','Wilson','Anderson','Thomas','Taylor','Moore','Jackson','Martin']::text[] AS last_names,
		ARRAY['New York','London','Toronto','Sydney','Berlin','Madrid','Chicago','Barcelona','Vancouver','Melbourne',
		      'Los Angeles','Paris','Amsterdam','Dublin','Rome','Lisbon','Vienna','Munich','Zurich','Stockholm']::text[] AS cities,
		ARRAY['USA','UK','Canada','Australia','Germany','Spain','France','Netherlands','Ireland','Italy',
		      'Portugal','Austria','Switzerland','Sweden']::text[] AS countries
)
INSERT INTO customers (
	first_name,
	last_name,
	email,
	city,
	country,
	registration_date,
	customer_segment
)
SELECT
	fn AS first_name,
	ln AS last_name,
	LOWER(fn || '.' || ln || '.' || gs::text || '@example.com') AS email,
	ct AS city,
	co AS country,
	CURRENT_DATE - ((random() * 365 * 3)::int) AS registration_date,
	CASE WHEN r < 0.15 THEN 'Premium'
	     WHEN r < 0.65 THEN 'Standard'
	     ELSE 'Basic' END AS customer_segment
FROM generate_series(1, :COUNT) AS gs
CROSS JOIN params p
CROSS JOIN (SELECT random() AS r) rand
-- pick random elements from arrays
CROSS JOIN LATERAL (
	SELECT p.first_names[(floor(random() * array_length(p.first_names, 1)) + 1)::int] AS fn
) f
CROSS JOIN LATERAL (
	SELECT p.last_names[(floor(random() * array_length(p.last_names, 1)) + 1)::int] AS ln
) l
CROSS JOIN LATERAL (
	SELECT p.cities[(floor(random() * array_length(p.cities, 1)) + 1)::int] AS ct
) c
CROSS JOIN LATERAL (
	SELECT p.countries[(floor(random() * array_length(p.countries, 1)) + 1)::int] AS co
) co2;

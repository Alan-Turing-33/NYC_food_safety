/*
Questions to Answer

(01) Which violations are most common, and where do they occur most frequently?

(02) Which cuisines and neighborhoods have the lowest food safety performance?

(03) How do restaurant grades and violations vary across boroughs and over time?

(04) Where should the city focus inspections, policies, or education to improve food safety?

Here’s what you should do:

Data Preparation

(11) Handle missing values (e.g., missing cuisine description or grades).

(12) Standardize cuisine names (e.g., “Chinese” vs “Asian/Chinese”).

(13) Convert inspection and grade dates to proper datetime format.

Overall Insights

(21) Count the total number of inspections by borough.

(22) Calculate the distribution of grades (A, B, C, etc.) across NYC.

(23) Identify the most common inspection types (Initial, Re-inspection, Pre-permit).

Violation Analysis

(31) Find the top 10 most frequent violations (e.g., “Evidence of mice,” “Improper food temperature”).

(32) Compare critical vs. non-critical violations.

(33) See which boroughs or neighborhoods have the highest rate of critical violations.

Cuisine Analysis

(41) Compare grades by cuisine type (e.g., Chinese vs American vs Italian).

(42) Find the top 5 cuisines with the lowest average scores.

(43) Identify cuisines with the highest proportion of “Critical” violations.

Geographic & Time Trends

(51) Visualize restaurant grades across boroughs (map or bar chart).

(52) Check if violations or scores have improved or worsened over time.

(53) Highlight if certain neighborhoods consistently perform worse.

Recommendations

(61) Suggest where targeted inspections or public health campaigns should focus.

(62) Identify cuisines/areas where more food safety training could reduce risks.

(63) Highlight policy opportunities (e.g., stricter enforcement in high-violation zones).
*/

show variables like "local_infile" ;
SHOW VARIABLES LIKE 'secure_file_priv';
set global local_infile = 1;

show variables like "local_infile" ;

CREATE TABLE raw_data (
    CAMIS TEXT,
    DBA   TEXT,
    BORO TEXT,
BUILDING TEXT,
STREET TEXT,
ZIPCODE TEXT,
PHONE TEXT,
CUISINE_DESCRIPTION TEXT,
INSPECTION_DATE TEXT,
ACTIONS  TEXT,
VIOLATION_CODE TEXT,
VIOLATION_DESCRIPTION TEXT,
CRITICAL_FLAG TEXT,
SCORE TEXT,
GRADE TEXT,
GRADE_DATE TEXT,
RECORD_DATE TEXT,
INSPECTION_TYPE TEXT,
Latitude TEXT,
Longitude TEXT,
Community_Board TEXT,
Council_District TEXT,
Census_Tract TEXT,
BIN TEXT,
BBL TEXT,
NTA TEXT,
Location_Point TEXT
);

LOAD DATA INFILE 'C:/mySQL/Uploads/DOHMH_New_York_City_Restaurant_Inspection_Results_20250919.csv'
INTO TABLE raw_data
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;  

show warnings;
select * 
from new_york_food_inspection.raw_data
limit 50;

#ensuring that the number identification CAMIS is used for one and only one restaurant, a number 1 indicates no doubles. we want this query to return empty    
select camis, count( distinct DBA) as doubles
from new_york_food_inspection.raw_data
group by  CAMIS
having doubles > 1
order by doubles desc; 

# reverse ensuring that the number identification CAMIS is used for one and only one restaurant, a number 1 indicates no doubles. 
#This will return chain restaurants. That is OK, we will use the CAMIS as restaurant identifier.      
select DBA , count( distinct camis) as doubles
from new_york_food_inspection.raw_data
group by  DBA
having doubles > 1
order by doubles desc; 

# overall sanitiy cehck for null. values and empty strings  
select 	sum(CAMIS is null ) as CAMIS_null,
		sum(CAMIS = "") as CAMIS_empty,
        sum(DBA is null ) as DBA_null, 
        sum(DBA = "") as DBA_empty,
		sum(BORO is null ) as BORO_null,
        sum(BORO = "") as BORO_empty,
        sum(Cuisine_description is null ) as Cuisine_description_null,
        sum(Cuisine_description = "") as Cuisine_description_empty,
        sum(Inspection_date is null ) as Inspection_date_null,
        sum(Inspection_date = "") as Inspection_date_empty,
        sum(Actions is null ) as Actions_null,
        sum(Actions = "") as Actions_empty,
        sum(Violation_code is null ) as Violation_code_null,
        sum(Violation_code = "") as Violations_empty 
        
from new_york_food_inspection.raw_data;

select  sum(INSPECTION_TYPE is null ) as INSPECTION_TYPE_null,
        sum(INSPECTION_TYPE  = "") as INSPECTION_TYPE_empty ,
        sum(critical_flag is null ) as critical_flag_null,
        sum(critical_flag  = "") as critical_flag_empty ,
        sum(score is null ) as score_null,
        sum(score  = "") as score_empty,
        sum(grade is null ) as grade_null,
        sum(grade  = "") as grade_empty, 
        sum(grade_date is null ) as grade_date_null,
        sum(grade_date   = "") as grade_date_empty, 
        sum(NTA is null ) as NTA_null,
        sum(NTA = "") as NTA_empty, 
        sum(location_point is null ) as location_point_null,
        sum(location_point = "") as location_point_empty
from new_york_food_inspection.raw_data;
# more checking 


# the total size of the DB 
SELECT count(*)
from new_york_food_inspection.raw_data;        


        
# an inspection is categorized by a date and a restarant. lets generate a unique key for inspections and calculate the the different types 
select concat(camis,"###",inspection_date) as inspection_id, max(inspection_type) as inspect1,  min(inspection_type) as inspect2, count(violation_code) as violations
from new_york_food_inspection.raw_data
group by  concat(camis, "###", inspection_date)
order by violations desc;

# looking at some of the worst inspections 
SELECT * 
from new_york_food_inspection.raw_data
where camis = "50166892" AND 
      INSPECTION_DATE = "05/21/2025";  

SELECT * 
from new_york_food_inspection.raw_data
where camis = "50147215" AND 
      INSPECTION_DATE = "09/05/2024";        

SELECT * 
from new_york_food_inspection.raw_data
where camis = "50129507" AND 
      INSPECTION_DATE = "05/31/2024";        
 
# The DB is organized as single entry per violation. Lets check if every entry is unique 
select camis, inspection_date, VIOLATION_CODE, count(*) as doubles
from new_york_food_inspection.raw_data
group by  CAMIS, inspection_date, violation_code 
having count(*) > 1 
order by doubles desc 
limit 50;

# while there are some doubles, we are good for the time interval of interest as the double entries in this time do not have a code violation 

# completing the raw data by add the inspection ID to the raw date and converting the inspection date to date format 

alter table new_york_food_inspection.raw_data 
 add column inspection_id text;

update new_york_food_inspection.raw_data
set inspection_id = concat(camis, "###", inspection_date) where
inspection_id is null;

alter table new_york_food_inspection.raw_data
 add column inspection_date2 date;

update new_york_food_inspection.raw_data
set inspection_date2 = STR_TO_DATE(inspection_date, '%m/%d/%Y')
where inspection_date2 is null;

# checking the year the entries were made 
select YEAR(inspection_date2) as Inspection_Year, count(*) as entries 
from new_york_food_inspection.raw_data
group by Inspection_Year
order by Inspection_Year;  
# it looks like 2022 - 2025 are the entries were all inspections are entered. This goes with the statement from the data dict that this covers 3 years. Most Likely 2022 and 2025 are not complete 

select year(inspection_date2) as year, count(distinct inspection_id) as c
from raw_data  
group by year
order by c DESC;

CREATE table New_york_food_inspection.clean_inspections
AS Select * from new_york_food_inspection.raw_data
where YEAR(inspection_date2) in (2022, 2023, 2024, 2025);

# see how we are distributed
select max(inspection_date), min(inspection_date)
from new_york_food_inspection.clean_inspections;
 

# answer (13), note that we will not use the grade date  
# going forward, we want the inspection_date column to be a real column, so we copy every back from the temporary 
ALTER TABLE New_york_food_inspection.clean_inspections
DROP COLUMN inspection_date;

ALTER TABLE New_york_food_inspection.clean_inspections
RENAME COLUMN inspection_date2   TO inspection_date;


ALTER TABLE new_york_food_inspection.clean_inspections
  ADD INDEX idx_camis (camis(20)),
  ADD INDEX idx_insp  (inspection_id(40)),
  ADD INDEX idx_boro  (boro(20)),
  ADD INDEX idx_nta   (nta(20)),
  ADD INDEX idx_date  (inspection_date);

###########################################################################################################################################################################
# this is where the data starts 


# lets see how the clean data compares to the original size: How many entries are eliminated?
Select  (Select count(*) from raw_data) as orig_size , count(*) as reduced_size,  abs(count(*) - (Select count(*) from new_york_food_inspection.raw_data)) as elim_entries
from New_york_food_inspection.clean_inspections; 

# lets clean up the cusine_descriptions and answer (11) and (12) 
select count(distinct cuisine_description) as number_of_cuisines
from New_york_food_inspection.clean_inspections; 

select cuisine_description, count(cuisine_description) as number_restaurants 
from New_york_food_inspection.clean_inspections
group by cuisine_description
order by number_restaurants desc; 


select count(*) as not_categorized
from New_york_food_inspection.clean_inspections 
where cuisine_description in ("", "Other","Not Listed/Not Applicable"); 

alter table New_york_food_inspection.clean_inspections
 add column cuisine_type text;
   
update New_york_food_inspection.clean_inspections
      set cuisine_type = (case  CUISINE_DESCRIPTION 
											   when "African" then "African"
                                               when "Afghan" then "African"
                                               when "Armenian"  then "African"
                                               when "Egyptian" then "African" 
                                               when "Moroccan"then "African" 
                                               when "Ethiopian" then "African" 
                                               when "American" then "American"
                                               when "Creole"then "American" 
                                               when "Creole/Cajun"then "American" 
                                               when "Cajun"then "American" 
                                               when "Californian" then "American" 
                                               when "Southwestern" then "American" 
                                               when "Steakhouse"then "American" 
                                               when "New American"then "American" 
                                               when "Barbecue" then "American" 
                                               when "Soul Food" then "American"
                                               when "Hamburgers" then "Hamburgers" 
                                               when "Bakery Products/Desserts"  then "Bakery"
                                               when "Bagels/Pretzels" then "Bakery" 
                                               when "Nuts/Confectionary" then "Bakery" 
                                               when "Donuts" then "Bakery" 
											   when "Mexican" then "Mexican"
                                               when "Tex-Mex" then "Mexican"
                                               when  "Haute Cuisine"  then "European"  
                                               when "French" then "European" 
                                               when "New French" then "European" 
                                               when  "English"then "European" 
                                               when  "Portuguese" then "European" 
                                               when  "Polish" then "European" 
                                               when  "German" then "European" 
                                               when  "Scandinavian" then "European" 
                                               when  "Spanish" then "European" 
                                               when  "Irish"then "European" 
                                               when  "Eastern European" then "European" 
                                               when  "Jewish/Kosher" then "European" 
                                               when  "Continental" then "European" 
                                               when   "Czech" then "European" 
                                               when  "Russian" then "European" 
                                               when  "Chinese" then "Asian" 
                                               when "Japanese" then "Asian" 
                                               when  "Asian/Asian Fusion" then "Asian" 
                                               when  "Korean" then "Asian" 
                                               when  "Thai"then "Asian" 
                                               when  "Southeast Asian" then "Asian" 
                                               when  "Fusion" then "Asian" 
                                               when  "Chinese/Cuban" then "Asian" 
                                               when  "Chinese/Japanese" then "Asian" 
                                               when  "Indonesian" then "Asian" 
                                               when  "Filipino" then "Asian" 
                                               when  "Coffee/Tea" then "Coffee/Tea"
                                               when  "Pizza" then "Pizza"
                                               when "Italian" then "Italian"
                                               when "Latin American" then "Latin American"
                                               when "Brazilian" then "Latin American"
                                               when  "Tapas" then "Latin American"
                                               when "Peruvian" then "Latin American"
                                               when  "Chilean" then "Latin American"
                                               when "Chimichurri" then "Latin American"
                                               when  "Coffee/Tea" then "Coffee/Tea"
                                               when "Mediterranean" then "Mediterranean"
                                               when "Middle Eastern" then "Mediterranean"
                                               when  "Greek" then "Mediterranean"
                                               when  "Turkish" then "Mediterranean"
                                               when  "Lebanese" then "Mediterranean"
                                               when   "Caribbean" then  "Island"
                                               when   "Hawaiian" then  "Island"
                                               when   "Chicken" then  "Chicken"
                                               when   "Indian" then "Indian"
                                               when   "Pakistani" then "Indian"
                                               when    "Bangladeshi" then "Indian"
                                               when    "Juice, Smoothies, Fruit Salads" then "Fruits"
                                               when    "Fruits/Vegetables" then "Fruits"
                                               when    "Bottled Beverages" then "Bar"
                                               when    "Sandwiches/Salads/Mixed Buffet" then "Subs&Salad" 
                                               when    "Soups/Salads/Sandwiches"then "Subs&Salad" 
                                               when    "Sandwiches"then "Subs&Salad" 
                                               when    "Salads"then "Subs&Salad" 
                                               when    "Seafood"  then "Seafood"
                                               when    "Pancakes/Waffles" then "Pancakes/Waffles"
                                               when    "Hotdogs" then "Hotdog"
                                               when    "Hotdogs/Pretzels" then "Hotdog"
                                               when    "Australian" then "Australian"
                                               when    "Vegetarian" then "Vegetarian"
                                               when    "Vegan" then "Vegetarian"
                                               when     "Frozen Desserts" then  "Frozen Desserts"
                                               end );

                                                
update clean_inspections set cuisine_type = "Mexican" where  (DBA like "%Mexican%" or  DBA like "%Taco%") and cuisine_type is null;

update clean_inspections set cuisine_type = "Asian" where  (DBA like "%Taiwan%" or DBA like "%China%" or DBA like "%Asia%" or DBA like "%Sushi%" or DBA like "%Hong Kong%") and cuisine_type is null;
update clean_inspections set cuisine_type = "Pizza" where  DBA like "%Pizz%" and cuisine_type is null;
update clean_inspections set cuisine_type = "Chicken" where  DBA like "%Chicken%"and cuisine_type is null;
update clean_inspections set cuisine_type = "Bar" where  (DBA like "% Bar %" or DBA like "% Bar" or DBA like "%Lounge%") and cuisine_type is null;
update clean_inspections set cuisine_type = "Subs&Salad" where  DBA like "%Deli%" and cuisine_type is null;
update clean_inspections set cuisine_type = "Bakery" where  DBA like "%Pretzels%" and cuisine_type is null;
update clean_inspections set cuisine_type = "Bakery" where  DBA like "%Bakery%" and cuisine_type is null;
update clean_inspections set cuisine_type = "Pancakes/Waffles" where  DBA like "%Crepes%" and cuisine_type is null;
update clean_inspections set cuisine_type = "Juice" where  DBA like "%Juice%" and cuisine_type is null;
update clean_inspections set cuisine_type = "Hamburgers" where  (DBA like "%Wendy's%" or DBA like "%Five Guys%" or DBA like "%Burger%") and cuisine_type is null;
update clean_inspections set cuisine_type = "Bakery" where  DBA like "%Dunkin%" and cuisine_type is null;
update clean_inspections set cuisine_type = "Coffee/Tea" where  (DBA like "%Cafe%" or DBA like "%Coffee%"  or DBA like "% Tea%" or DBA like "%starbucks%")  and cuisine_type is null;

# LET'S CHECK HOW GOOD WE DID 

SELECT cuisine_description, count(*) as not_attached 
from  New_york_food_inspection.clean_inspections
where cuisine_type is Null 
group by cuisine_description;

SELECT count(*) as unassigned
from  New_york_food_inspection.clean_inspections
where cuisine_type is Null ;

SELECT max(cuisine_description), DBA, count(*)
from  New_york_food_inspection.clean_inspections
where cuisine_type is Null 
group by DBA
order by count(*) desc;

SELECT count(distinct cuisine_type)
from  New_york_food_inspection.clean_inspections;

ALTER TABLE new_york_food_inspection.clean_inspections
  ADD COLUMN score_num DECIMAL(5,2);

UPDATE new_york_food_inspection.clean_inspections
SET score_num = CAST(NULLIF(TRIM(score), '') AS DECIMAL(5,2));


#############################################################################################################
# Start of the actual analysis 
#############################################################################################################

# Answer (21) 
# calculate the inspections and the restarants for each boro 
select boro, count(distinct inspection_id) as inspections,  count(distinct CAMIS) as restaurants, round(count(distinct inspection_id) / count(distinct CAMIS),2) as ratio_inspections_restarants
from new_york_food_inspection.clean_inspections
group by  boro; 

#grand total :
select count(distinct inspection_id) as inspections,  count(distinct CAMIS) as restaurants, round(count(distinct inspection_id) / count(distinct CAMIS),2) as ratio_inspections_restarants
from new_york_food_inspection.clean_inspections; 

# answer (22)
# calculating the grade distribution per inspection boro 
WITH insp AS (
  SELECT inspection_id,
         MAX(boro)  AS boro,
         MAX(grade) AS grade
  FROM new_york_food_inspection.clean_inspections
  GROUP BY inspection_id
)
SELECT boro,
       COUNT(inspection_id) AS graded_inspections,
       ROUND(100 * SUM(grade = 'A') / COUNT(*), 2) AS pct_a,
       ROUND(100 * SUM(grade = 'B') / COUNT(*), 2) AS pct_b,
       ROUND(100 * SUM(grade = 'C') / COUNT(*), 2) AS pct_c
FROM insp
WHERE grade IN ('A','B','C')
GROUP BY boro
ORDER BY pct_a DESC; 

# Answer (23) 
# find most common inspection types and their percentage 
with inspection_class as (Select max(INSPECTION_TYPE) as INSPECTION_TYPE, inspection_id  
from new_york_food_inspection.clean_inspections
group by  inspection_id) 
select inspection_type, 
 count(inspection_id) as inspections, 
 round(100 * count(inspection_id) / (select count(inspection_id) from inspection_class) , 2) as inspect_pct  
from inspection_class
group by INSPECTION_TYPE
order by inspections desc
limit 5 ; 
 
# calculate the inspections and the restarants for each boro per year 

select year(inspection_date) as year, boro,  count(distinct inspection_id) as inspections,  count(distinct CAMIS) as restaurants, count(distinct inspection_id) / count(distinct CAMIS) as ratio_inspections_restarants
from new_york_food_inspection.clean_inspections
group by  year(inspection_date), boro ; 

# Answer (31) 
# get the 10 most common inspection types 

Select inspection_type, 
         count(distinct inspection_id) as volume, 
         round(count(distinct inspection_id) * 100/(Select count(distinct inspection_id) as t from clean_inspections), 2) as percentage  
from new_york_food_inspection.clean_inspections
group by inspection_type 
order by volume desc
limit 10; 

# answer (33) 
# overall violations per boro and year  
select year (inspection_date) as year,  boro, 
        count(DISTINCT CAMIS) as restaurants, 
        sum(VIOLATION_CODE != "") as total_violations, 
        sum(CRITICAL_FLAG = "Critical") as critical, 
        sum(VIOLATION_CODE != "")/count(DISTINCT CAMIS) as violation_per_restaurant,    
        sum(CRITICAL_FLAG = "Critical")/count(DISTINCT CAMIS) as Critical_violation_per_restaurant  
from new_york_food_inspection.clean_inspections
group by year (inspection_date), boro
order by year, boro;

# calculate the inspections and the violations per inspection for each cusine 

with inspections as (select inspection_id, max(inspection_type) as inspect_type,  max(CUISINE_DESCRIPTION) as CUISINE_type, count(violation_code) as violations, max(actions) as actions
from new_york_food_inspection.clean_inspections
group by  concat(camis, " ", inspection_date))
select CUISINE_type, count(inspection_id), sum(violations) as total_violations, sum(violations)/count(inspection_id) as violation_per_inspection   
from inspections 
group by CUISINE_type
order by count(inspection_id) desc;


select cuisine_type, count(DISTINCT CAMIS) as restaurants, sum(VIOLATION_CODE != "") as total_violations, sum(VIOLATION_CODE != "")/count(DISTINCT CAMIS) as violation_per_restuarant   
from new_york_food_inspection.clean_inspections 
 group by cuisine_type
 having count(DISTINCT CAMIS) > 100
order by violation_per_restuarant desc
limit 5;

# Answer (31)
# find the 10 most common violations 
select VIOLATION_CODE, 
max(violation_description) as description, 
sum(VIOLATION_CODE != "")  as total_violations, 
max(CRITICAL_FLAG = "Critical")  as critical
from new_york_food_inspection.clean_inspections 
group by VIOLATION_CODE
order by total_violations desc
limit 10;

# answer (
# compare the violation codes and their distribution over the boros 
select VIOLATION_CODE, 
 max(violation_description) as description, 
 max(CRITICAL_FLAG = "Critical") as critical,
sum(VIOLATION_CODE != "") as total_violations, 
sum(boro="Queens" and VIOLATION_CODE != "") as Queens, 
sum(boro="Staten Island" and VIOLATION_CODE != "") as Staten_Island,
sum(boro="Manhattan" and VIOLATION_CODE != "") as Manhattan, 
sum(boro="Brooklyn" and VIOLATION_CODE != "") as  Brooklyn, 
sum(boro="Bronx" and VIOLATION_CODE != "") as  Bronx
from new_york_food_inspection.clean_inspections 
group by VIOLATION_CODE
order by total_violations desc
limit 10;


# Answer (41) 
# calculating the grade distribution per cuisine 
# assumption is that all inspection records have the same cuisone type 
# if the grades differ for on inspection, than the lowest grade will be uses (for A and B only B will be used)  
WITH insp AS (
  SELECT inspection_id,
         MAX(cuisine_type)  AS cuisine_type,
         MAX(grade) AS grade
  FROM new_york_food_inspection.clean_inspections
  GROUP BY inspection_id
)
SELECT cuisine_type,
       COUNT(inspection_id) AS graded_inspections,
       ROUND(100 * SUM(grade = 'A') / COUNT(*), 2) AS pct_a,
       ROUND(100 * SUM(grade = 'B') / COUNT(*), 2) AS pct_b,
       ROUND(100 * SUM(grade = 'C') / COUNT(*), 2) AS pct_c
FROM insp
WHERE grade IN ('A','B','C') and cuisine_type is not null
GROUP BY cuisine_type
having graded_inspections > 100
ORDER BY pct_a DESC; 

# Answer (42)
# find the average score per cusine type and show the 5 lowest cuisine types. Note that a low score is a good result  
WITH insp AS (
  SELECT inspection_id,
         max(cuisine_type) AS cuisine_type,
         avg(score_num) AS score
  FROM new_york_food_inspection.clean_inspections
  where cuisine_type is not NULL
  GROUP BY inspection_id
)
select cuisine_type, avg(score) as score, count(inspection_id) as inspections 
from insp
group by cuisine_type
having count(inspection_id) >= 100
order by score 
limit 5;


### investigating the neighbourhood 

SELECT COUNT(*) AS total_rows,
       SUM(nta IS NULL) AS nta_null,
       SUM(nta = '') AS nta_empty,
       COUNT(DISTINCT nta) AS distinct_nta
FROM new_york_food_inspection.clean_inspections;

SELECT nta, boro, COUNT(DISTINCT camis) AS restaurants
FROM new_york_food_inspection.clean_inspections
GROUP BY nta, boro
ORDER BY restaurants DESC
LIMIT 20;

# answer (33) 
# calculate the rate of critical violations 
SELECT nta,
       boro,
       COUNT(DISTINCT camis) AS restaurants,
       COUNT(DISTINCT inspection_id) AS inspections,
       SUM(violation_code <> '') AS violations,
       SUM(violation_code <> '') / COUNT(DISTINCT inspection_id) AS violations_per_inspection,
       SUM(critical_flag = 'Critical') / SUM(violation_code <> '') AS critical_share
FROM new_york_food_inspection.clean_inspections
WHERE nta <> ''
GROUP BY nta, boro
HAVING COUNT(DISTINCT camis) >= 50
ORDER BY violations_per_inspection DESC
LIMIT 15;


# decoding the neighbourbourhood codes intop names using the avove result 

SELECT n.`Geographic Area - Neighborhood Tabulation Area (NTA)* Name` AS neighborhood,
       c.boro,
       COUNT(DISTINCT c.camis) AS restaurants,
       COUNT(DISTINCT c.inspection_id) AS inspections,
       SUM(c.violation_code <> '') AS violations,
       ROUND(SUM(c.violation_code <> '') / COUNT(DISTINCT c.inspection_id), 2) AS violations_per_inspection,
       ROUND(100 * SUM(c.critical_flag = 'Critical') / SUM(c.violation_code <> ''), 1) AS critical_share_pct
FROM new_york_food_inspection.clean_inspections c
JOIN nta_new_york_city n ON c.nta = n.`Geographic Area - Neighborhood Tabulation Area (NTA)* Code`
WHERE c.nta <> ''
GROUP BY n.`Geographic Area - Neighborhood Tabulation Area (NTA)* Name`, c.boro
HAVING COUNT(DISTINCT c.camis) >= 50
ORDER BY violations_per_inspection DESC;


#Answer (43) 

Select cuisine_type, ROUND(100 * SUM(critical_flag = 'Critical') / SUM(violation_code <> ''), 1) AS critical_share_pct
from new_york_food_inspection.clean_inspections
where cuisine_type is not NULL
group by cuisine_type
order by critical_share_pct desc
limit 10; 


#Answer 52
WITH insp AS (
  SELECT inspection_id,
         MAX(year(inspection_date)) AS year,
         MAX(month(inspection_date)) AS month,
         MAX(score_num) AS score
  FROM new_york_food_inspection.clean_inspections
  GROUP BY inspection_id)
  
Select  avg(score), (year - 2022) * 12 + month as running_month 
from insp
group by (year - 2022) * 12 + month
order by running_month;

with NTA_score as (Select  avg(score) as score, year (inspection_date) as year, NTA 
from new_york_food_inspection.clean_inspections
group by year (inspection_date), NTA
having score > 25 and count(distinct inspection_Id) > 25 and NTA <> "")
select NTA,  max(n.`Geographic Area - Neighborhood Tabulation Area (NTA)* Name`), max(n.`Geographic Area - Borough`), count(score) as placement
from NTA_score join new_york_food_inspection.nta_new_york_city as n on NTA_score.NTA = n.`Geographic Area - Neighborhood Tabulation Area (NTA)* Code`
group by NTA
order by placement desc
limit 10;




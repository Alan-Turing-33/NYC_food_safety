CREATE PROCEDURE `load_CSV` ()
BEGIN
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

LOAD DATA LOCAL INFILE 'G:\My Drive\data\Alex_the_Analyst\project_New_york_food_violations\DOHMH_New_York_City_Restaurant_Inspection_Results_20250919.csv'
INTO TABLE staging_orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"' 
ESCAPED BY ''              -- Disables '\' escaping so Windows paths/backslashes don't break rows
LINES TERMINATED BY '\r\n'   -- Use '\r\n' if the file came from Windows
IGNORE 1 ROWS;   
END

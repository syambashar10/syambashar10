CREATE TABLE specialty(specialty_id INTEGER PRIMARY KEY, name TEXT NOT NULL, sla_minutes INTEGER NOT NULL CHECK(sla_minutes>0));
INSERT INTO specialty VALUES(1,'General medicine',60),(2,'Orthopedics',90),(3,'Cardiology',75),(4,'Dermatology',60),(5,'Pediatrics',45),(6,'Neurology',90);
CREATE TABLE encounter(encounter_id INTEGER PRIMARY KEY,specialty_id INTEGER REFERENCES specialty,arrival TEXT NOT NULL,service_start TEXT,discharge TEXT,status TEXT NOT NULL CHECK(status IN('completed','left_without_service')),CHECK((status='completed' AND service_start IS NOT NULL AND discharge IS NOT NULL AND arrival<=service_start AND service_start<=discharge) OR (status='left_without_service' AND service_start IS NULL AND discharge IS NULL)));
WITH RECURSIVE n(i) AS(SELECT 1 UNION ALL SELECT i+1 FROM n WHERE i<12000),
seed AS (SELECT i,1+(i*13)%6 sp,datetime('2026-01-01',printf('+%d minutes',(i*137)%129600)) arrival,10+(i*19)%150+CASE WHEN i%7=0 THEN 40 ELSE 0 END wait,15+(i*23)%65 duration FROM n)
INSERT INTO encounter SELECT i,sp,arrival,CASE WHEN i%29<>0 THEN datetime(arrival,printf('+%d minutes',wait)) END,CASE WHEN i%29<>0 THEN datetime(arrival,printf('+%d minutes',wait+duration)) END,CASE WHEN i%29=0 THEN 'left_without_service' ELSE 'completed' END FROM seed;
CREATE INDEX ix_encounter_specialty_arrival ON encounter(specialty_id,arrival);

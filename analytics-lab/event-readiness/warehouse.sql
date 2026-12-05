CREATE TABLE venue(venue_id INTEGER PRIMARY KEY, zone TEXT NOT NULL, name TEXT NOT NULL);
CREATE TABLE asset(asset_id INTEGER PRIMARY KEY, name TEXT NOT NULL, criticality INTEGER NOT NULL CHECK(criticality BETWEEN 1 AND 3));
CREATE TABLE event(event_id INTEGER PRIMARY KEY, name TEXT NOT NULL);
CREATE TABLE requirement(event_id INTEGER REFERENCES event, venue_id INTEGER REFERENCES venue, asset_id INTEGER REFERENCES asset, revision INTEGER CHECK(revision>0), required INTEGER NOT NULL CHECK(required>=0), PRIMARY KEY(event_id,venue_id,asset_id,revision));
CREATE TABLE inspection(event_id INTEGER REFERENCES event, venue_id INTEGER REFERENCES venue, asset_id INTEGER REFERENCES asset, round INTEGER CHECK(round>0), present INTEGER NOT NULL CHECK(present>=0), damaged INTEGER NOT NULL CHECK(damaged BETWEEN 0 AND present), PRIMARY KEY(event_id,venue_id,asset_id,round));
INSERT INTO event VALUES(1,'Simulation A'),(2,'Simulation B'),(3,'Simulation C');
INSERT INTO asset VALUES(1,'Desk',2),(2,'Chair',2),(3,'Refrigerator',1),(4,'Radio',3),(5,'Network kit',3),(6,'Bin',1);
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i+1 FROM n WHERE i<66)
INSERT INTO venue SELECT i,CASE WHEN i<=50 THEN 'Garage' ELSE 'Villa' END,printf('Venue %02d',i) FROM n;
INSERT INTO requirement SELECT e.event_id,v.venue_id,a.asset_id,1,2+(e.event_id*7+v.venue_id*3+a.asset_id*5)%30 FROM event e CROSS JOIN venue v CROSS JOIN asset a;
INSERT INTO requirement SELECT event_id,venue_id,asset_id,2,MAX(0,required+(venue_id+asset_id)%7-3) FROM requirement WHERE revision=1;
INSERT INTO inspection SELECT event_id,venue_id,asset_id,1,MAX(0,required-(venue_id+asset_id)%5),0 FROM requirement WHERE revision=2;
INSERT INTO inspection SELECT event_id,venue_id,asset_id,2,MAX(0,required-(venue_id+asset_id+event_id)%4),CASE WHEN required>=4 AND venue_id%9=0 THEN 1 ELSE 0 END FROM requirement WHERE revision=2 AND venue_id%8<>0;
CREATE INDEX ix_requirement_latest ON requirement(event_id,venue_id,asset_id,revision DESC);
CREATE INDEX ix_inspection_latest ON inspection(event_id,venue_id,asset_id,round DESC);

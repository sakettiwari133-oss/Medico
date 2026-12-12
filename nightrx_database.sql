BEGIN TRANSACTION;
CREATE TABLE cities (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    city_key    TEXT NOT NULL UNIQUE,
    label       TEXT NOT NULL,
    center_lat  REAL NOT NULL,
    center_lng  REAL NOT NULL
);
INSERT INTO "cities" VALUES(1,'greaternoida','Greater Noida, UP',28.4744,77.504);
INSERT INTO "cities" VALUES(2,'noida','Noida (Sector 62)',28.628,77.3649);
INSERT INTO "cities" VALUES(3,'delhi','Connaught Place, Delhi',28.6315,77.2167);
CREATE TABLE medicines (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    slug        TEXT NOT NULL UNIQUE,
    label       TEXT NOT NULL,
    category    TEXT NOT NULL,
    description TEXT NOT NULL,
    rx_required INTEGER NOT NULL DEFAULT 0 CHECK (rx_required IN (0,1)),
    unit        TEXT NOT NULL,
    base_price  REAL NOT NULL
);
INSERT INTO "medicines" VALUES(1,'paracetamol','Paracetamol','Pain & Fever','Reduces fever and relieves mild to moderate pain, from headaches to body ache.',0,'strip of 10 tablets',28.0);
INSERT INTO "medicines" VALUES(2,'azithromycin','Azithromycin','Antibiotic','Treats bacterial infections such as throat, sinus and chest infections.',1,'strip of 3 tablets',95.0);
INSERT INTO "medicines" VALUES(3,'cetirizine','Cetirizine','Allergy','Relieves sneezing, runny nose, watery eyes and itching from allergies.',0,'strip of 10 tablets',22.0);
INSERT INTO "medicines" VALUES(4,'insulin','Insulin','Diabetes','Injectable hormone used to manage blood sugar levels in diabetes.',1,'vial, 10 ml',420.0);
INSERT INTO "medicines" VALUES(5,'ibuprofen','Ibuprofen','Pain & Inflammation','Relieves pain, swelling and inflammation from injuries or arthritis.',0,'strip of 10 tablets',32.0);
INSERT INTO "medicines" VALUES(6,'amoxicillin','Amoxicillin','Antibiotic','Broad-spectrum antibiotic used for a wide range of bacterial infections.',1,'strip of 10 capsules',88.0);
INSERT INTO "medicines" VALUES(7,'ors','ORS Rehydration Salts','Hydration','Replaces fluids and salts lost through dehydration, diarrhea or heat.',0,'pack of 1 sachet',20.0);
INSERT INTO "medicines" VALUES(8,'pantoprazole','Pantoprazole','Digestive','Reduces stomach acid production; used for acidity, reflux and ulcers.',0,'strip of 10 tablets',65.0);
INSERT INTO "medicines" VALUES(9,'metformin','Metformin','Diabetes','Helps control blood sugar levels in type 2 diabetes.',1,'strip of 10 tablets',35.0);
INSERT INTO "medicines" VALUES(10,'aspirin','Aspirin','Pain & Heart','Relieves mild pain and, in low doses, helps protect heart health.',0,'strip of 10 tablets',18.0);
INSERT INTO "medicines" VALUES(11,'cough_syrup','Cough Syrup','Respiratory','Soothes cough, throat irritation and congestion.',0,'bottle, 100 ml',110.0);
INSERT INTO "medicines" VALUES(12,'vitamin_c','Vitamin C','Vitamins','Supports immunity and general wellness with daily vitamin C.',0,'strip of 15 tablets',40.0);
INSERT INTO "medicines" VALUES(13,'antacid','Antacid','Digestive','Fast relief from acidity, heartburn and indigestion.',0,'bottle, 200 ml',95.0);
INSERT INTO "medicines" VALUES(14,'bandage','Bandage / First Aid','First Aid','Sterile dressing for covering and protecting cuts and wounds.',0,'pack, 1 roll',45.0);
INSERT INTO "medicines" VALUES(15,'omeprazole','Omeprazole','Digestive','Reduces acid production, used to treat reflux and stomach ulcers.',0,'strip of 10 capsules',58.0);
INSERT INTO "medicines" VALUES(16,'losartan','Losartan','Cardiac','Helps control high blood pressure and protects the heart.',1,'strip of 10 tablets',75.0);
INSERT INTO "medicines" VALUES(17,'atorvastatin','Atorvastatin','Cardiac','Lowers cholesterol levels to reduce risk of heart disease.',1,'strip of 10 tablets',82.0);
INSERT INTO "medicines" VALUES(18,'salbutamol','Salbutamol Inhaler','Respiratory','Relieves asthma symptoms and sudden breathing difficulty.',1,'inhaler, 200 doses',165.0);
INSERT INTO "medicines" VALUES(19,'diclofenac_gel','Diclofenac Gel','Pain & Inflammation','Topical gel for muscle, joint and back pain relief.',0,'tube, 30 g',98.0);
INSERT INTO "medicines" VALUES(20,'multivitamin','Multivitamin','Vitamins','Daily supplement covering essential vitamins and minerals.',0,'strip of 15 tablets',150.0);
INSERT INTO "medicines" VALUES(21,'loratadine','Loratadine','Allergy','Non-drowsy relief from allergy symptoms like sneezing and itching.',0,'strip of 10 tablets',38.0);
INSERT INTO "medicines" VALUES(22,'domperidone','Domperidone','Digestive','Relieves nausea, vomiting and bloating.',0,'strip of 10 tablets',30.0);
CREATE TABLE stores (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    city_id       INTEGER NOT NULL REFERENCES cities(id) ON DELETE CASCADE,
    name          TEXT NOT NULL,
    address       TEXT NOT NULL,
    lat           REAL NOT NULL,
    lng           REAL NOT NULL,
    phone         TEXT NOT NULL,
    is_24_hours   INTEGER NOT NULL DEFAULT 0 CHECK (is_24_hours IN (0,1)),
    open_time     TEXT,
    close_time    TEXT,
    price_factor  REAL NOT NULL DEFAULT 1.0
);
INSERT INTO "stores" VALUES(1,1,'LifeCare 24x7 Pharmacy','Alpha 1 Market, Greater Noida',28.4771,77.5063,'+91 90000 11122',1,NULL,NULL,1.05);
INSERT INTO "stores" VALUES(2,1,'Apollo Pharmacy','Gamma 2, Greater Noida',28.4695,77.4988,'+91 90000 22233',0,'08:00','23:00',1.15);
INSERT INTO "stores" VALUES(3,1,'Om Sai Medicos','Beta 1 Commercial Belt, Greater Noida',28.4812,77.5102,'+91 90000 33344',0,'07:00','22:00',0.92);
INSERT INTO "stores" VALUES(4,1,'MedPlus Health Services','Pari Chowk, Greater Noida',28.465,77.5039,'+91 90000 44455',1,NULL,NULL,0.97);
INSERT INTO "stores" VALUES(5,1,'Sharma Medicos','Surajpur Site C, Greater Noida',28.489,77.495,'+91 90000 55566',0,'09:00','21:30',0.9);
INSERT INTO "stores" VALUES(6,1,'City Care Pharmacy','Knowledge Park III, Greater Noida',28.4715,77.489,'+91 90000 66677',0,'00:00','02:00',1.1);
INSERT INTO "stores" VALUES(7,2,'Guardian Pharmacy','Sector 62 Market, Noida',28.6255,77.3661,'+91 90111 11122',1,NULL,NULL,1.08);
INSERT INTO "stores" VALUES(8,2,'Netmeds Store','Sector 59, Noida',28.6161,77.369,'+91 90111 22233',0,'08:30','22:30',0.88);
INSERT INTO "stores" VALUES(9,2,'Wellness Forever','Sector 18, Noida',28.5698,77.326,'+91 90111 33344',0,'09:00','23:00',1.02);
INSERT INTO "stores" VALUES(10,2,'Metro Medicals','Sector 50, Noida',28.5735,77.3625,'+91 90111 44455',0,'07:30','21:00',0.95);
INSERT INTO "stores" VALUES(11,2,'Sunrise Pharmacy 24/7','Sector 76, Noida',28.5992,77.3809,'+91 90111 55566',1,NULL,NULL,1.12);
INSERT INTO "stores" VALUES(12,2,'HealthKart Plus','Sector 15, Noida',28.5847,77.3178,'+91 90111 66677',0,'00:00','01:30',1.18);
INSERT INTO "stores" VALUES(13,3,'Fortis La Femme Pharmacy','Inner Circle, CP, Delhi',28.633,77.2192,'+91 90222 11122',1,NULL,NULL,1.2);
INSERT INTO "stores" VALUES(14,3,'Shree Balaji Pharmacy','Janpath, Delhi',28.626,77.2183,'+91 90222 22233',0,'08:00','22:00',1.06);
INSERT INTO "stores" VALUES(15,3,'MedPlus Health Services','Barakhamba Road, Delhi',28.63,77.226,'+91 90222 33344',0,'09:00','21:00',0.98);
INSERT INTO "stores" VALUES(16,3,'Apollo Pharmacy','Panchkuian Road, Delhi',28.6395,77.205,'+91 90222 44455',1,NULL,NULL,1.14);
INSERT INTO "stores" VALUES(17,3,'City Care Pharmacy','Gole Market, Delhi',28.636,77.202,'+91 90222 55566',0,'07:00','23:30',0.93);
INSERT INTO "stores" VALUES(18,3,'Netmeds Store','Karol Bagh, Delhi',28.652,77.19,'+91 90222 66677',0,'00:00','01:00',1.03);
CREATE TABLE medicine_aliases (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    medicine_id INTEGER NOT NULL REFERENCES medicines(id) ON DELETE CASCADE,
    alias       TEXT NOT NULL
);
INSERT INTO "medicine_aliases" VALUES(1,1,'dolo 650');
INSERT INTO "medicine_aliases" VALUES(2,1,'crocin');
INSERT INTO "medicine_aliases" VALUES(3,1,'calpol');
INSERT INTO "medicine_aliases" VALUES(4,1,'paracip');
INSERT INTO "medicine_aliases" VALUES(5,2,'azithral');
INSERT INTO "medicine_aliases" VALUES(6,2,'azee');
INSERT INTO "medicine_aliases" VALUES(7,2,'zithromax');
INSERT INTO "medicine_aliases" VALUES(8,3,'cetrizine');
INSERT INTO "medicine_aliases" VALUES(9,3,'okacet');
INSERT INTO "medicine_aliases" VALUES(10,3,'zyrtec');
INSERT INTO "medicine_aliases" VALUES(11,4,'humalog');
INSERT INTO "medicine_aliases" VALUES(12,4,'lantus');
INSERT INTO "medicine_aliases" VALUES(13,4,'novorapid');
INSERT INTO "medicine_aliases" VALUES(14,5,'brufen');
INSERT INTO "medicine_aliases" VALUES(15,5,'combiflam');
INSERT INTO "medicine_aliases" VALUES(16,6,'mox');
INSERT INTO "medicine_aliases" VALUES(17,6,'novamox');
INSERT INTO "medicine_aliases" VALUES(18,7,'electral');
INSERT INTO "medicine_aliases" VALUES(19,7,'ors');
INSERT INTO "medicine_aliases" VALUES(20,8,'pan 40');
INSERT INTO "medicine_aliases" VALUES(21,8,'pantocid');
INSERT INTO "medicine_aliases" VALUES(22,9,'glycomet');
INSERT INTO "medicine_aliases" VALUES(23,9,'glucophage');
INSERT INTO "medicine_aliases" VALUES(24,10,'ecosprin');
INSERT INTO "medicine_aliases" VALUES(25,10,'disprin');
INSERT INTO "medicine_aliases" VALUES(26,11,'benadryl');
INSERT INTO "medicine_aliases" VALUES(27,11,'ascoril');
INSERT INTO "medicine_aliases" VALUES(28,11,'corex');
INSERT INTO "medicine_aliases" VALUES(29,12,'limcee');
INSERT INTO "medicine_aliases" VALUES(30,12,'celin');
INSERT INTO "medicine_aliases" VALUES(31,13,'digene');
INSERT INTO "medicine_aliases" VALUES(32,13,'gelusil');
INSERT INTO "medicine_aliases" VALUES(33,13,'eno');
INSERT INTO "medicine_aliases" VALUES(34,14,'band-aid');
INSERT INTO "medicine_aliases" VALUES(35,14,'dressing');
INSERT INTO "medicine_aliases" VALUES(36,15,'omez');
INSERT INTO "medicine_aliases" VALUES(37,15,'ocid');
INSERT INTO "medicine_aliases" VALUES(38,16,'losar');
INSERT INTO "medicine_aliases" VALUES(39,16,'covance');
INSERT INTO "medicine_aliases" VALUES(40,17,'atorva');
INSERT INTO "medicine_aliases" VALUES(41,17,'lipicure');
INSERT INTO "medicine_aliases" VALUES(42,18,'asthalin');
INSERT INTO "medicine_aliases" VALUES(43,18,'ventolin');
INSERT INTO "medicine_aliases" VALUES(44,19,'voveran');
INSERT INTO "medicine_aliases" VALUES(45,19,'moov');
INSERT INTO "medicine_aliases" VALUES(46,20,'revital');
INSERT INTO "medicine_aliases" VALUES(47,20,'supradyn');
INSERT INTO "medicine_aliases" VALUES(48,21,'lorfast');
INSERT INTO "medicine_aliases" VALUES(49,21,'claritin');
INSERT INTO "medicine_aliases" VALUES(50,22,'domstal');
INSERT INTO "medicine_aliases" VALUES(51,22,'vomistop');
CREATE TABLE inventory (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    store_id      INTEGER NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
    medicine_id   INTEGER NOT NULL REFERENCES medicines(id) ON DELETE CASCADE,
    status        TEXT NOT NULL CHECK (status IN ('in_stock','low_stock','out_of_stock')),
    price         REAL NOT NULL,
    UNIQUE(store_id, medicine_id)
);
INSERT INTO "inventory" VALUES(1,1,1,'in_stock',30.0);
INSERT INTO "inventory" VALUES(2,1,2,'low_stock',100.0);
INSERT INTO "inventory" VALUES(3,1,3,'in_stock',25.0);
INSERT INTO "inventory" VALUES(4,1,4,'in_stock',440.0);
INSERT INTO "inventory" VALUES(5,1,7,'in_stock',20.0);
INSERT INTO "inventory" VALUES(6,1,14,'in_stock',45.0);
INSERT INTO "inventory" VALUES(7,1,15,'in_stock',60.0);
INSERT INTO "inventory" VALUES(8,1,21,'low_stock',40.0);
INSERT INTO "inventory" VALUES(9,2,1,'in_stock',30.0);
INSERT INTO "inventory" VALUES(10,2,5,'in_stock',35.0);
INSERT INTO "inventory" VALUES(11,2,6,'out_of_stock',100.0);
INSERT INTO "inventory" VALUES(12,2,12,'in_stock',45.0);
INSERT INTO "inventory" VALUES(13,2,13,'in_stock',110.0);
INSERT INTO "inventory" VALUES(14,2,17,'in_stock',95.0);
INSERT INTO "inventory" VALUES(15,2,20,'in_stock',170.0);
INSERT INTO "inventory" VALUES(16,3,1,'low_stock',25.0);
INSERT INTO "inventory" VALUES(17,3,11,'in_stock',100.0);
INSERT INTO "inventory" VALUES(18,3,7,'in_stock',20.0);
INSERT INTO "inventory" VALUES(19,3,10,'in_stock',15.0);
INSERT INTO "inventory" VALUES(20,3,22,'in_stock',30.0);
INSERT INTO "inventory" VALUES(21,4,4,'in_stock',405.0);
INSERT INTO "inventory" VALUES(22,4,9,'in_stock',35.0);
INSERT INTO "inventory" VALUES(23,4,8,'in_stock',65.0);
INSERT INTO "inventory" VALUES(24,4,1,'in_stock',25.0);
INSERT INTO "inventory" VALUES(25,4,16,'in_stock',75.0);
INSERT INTO "inventory" VALUES(26,4,19,'in_stock',95.0);
INSERT INTO "inventory" VALUES(27,5,3,'in_stock',20.0);
INSERT INTO "inventory" VALUES(28,5,13,'low_stock',85.0);
INSERT INTO "inventory" VALUES(29,5,14,'in_stock',40.0);
INSERT INTO "inventory" VALUES(30,5,12,'in_stock',35.0);
INSERT INTO "inventory" VALUES(31,6,1,'in_stock',30.0);
INSERT INTO "inventory" VALUES(32,6,2,'in_stock',105.0);
INSERT INTO "inventory" VALUES(33,6,11,'low_stock',120.0);
INSERT INTO "inventory" VALUES(34,6,18,'in_stock',180.0);
INSERT INTO "inventory" VALUES(35,7,1,'in_stock',30.0);
INSERT INTO "inventory" VALUES(36,7,4,'in_stock',455.0);
INSERT INTO "inventory" VALUES(37,7,7,'in_stock',20.0);
INSERT INTO "inventory" VALUES(38,7,5,'low_stock',35.0);
INSERT INTO "inventory" VALUES(39,7,16,'in_stock',80.0);
INSERT INTO "inventory" VALUES(40,8,6,'in_stock',75.0);
INSERT INTO "inventory" VALUES(41,8,3,'in_stock',20.0);
INSERT INTO "inventory" VALUES(42,8,12,'out_of_stock',35.0);
INSERT INTO "inventory" VALUES(43,8,20,'in_stock',130.0);
INSERT INTO "inventory" VALUES(44,9,1,'in_stock',30.0);
INSERT INTO "inventory" VALUES(45,9,13,'in_stock',95.0);
INSERT INTO "inventory" VALUES(46,9,10,'in_stock',20.0);
INSERT INTO "inventory" VALUES(47,9,22,'in_stock',30.0);
INSERT INTO "inventory" VALUES(48,10,8,'in_stock',60.0);
INSERT INTO "inventory" VALUES(49,10,9,'low_stock',35.0);
INSERT INTO "inventory" VALUES(50,10,14,'in_stock',45.0);
INSERT INTO "inventory" VALUES(51,10,15,'in_stock',55.0);
INSERT INTO "inventory" VALUES(52,11,11,'in_stock',125.0);
INSERT INTO "inventory" VALUES(53,11,1,'in_stock',30.0);
INSERT INTO "inventory" VALUES(54,11,7,'low_stock',20.0);
INSERT INTO "inventory" VALUES(55,11,19,'in_stock',110.0);
INSERT INTO "inventory" VALUES(56,12,2,'in_stock',110.0);
INSERT INTO "inventory" VALUES(57,12,4,'out_of_stock',495.0);
INSERT INTO "inventory" VALUES(58,12,21,'in_stock',45.0);
INSERT INTO "inventory" VALUES(59,13,1,'in_stock',35.0);
INSERT INTO "inventory" VALUES(60,13,4,'in_stock',505.0);
INSERT INTO "inventory" VALUES(61,13,8,'in_stock',80.0);
INSERT INTO "inventory" VALUES(62,13,17,'in_stock',100.0);
INSERT INTO "inventory" VALUES(63,14,5,'in_stock',35.0);
INSERT INTO "inventory" VALUES(64,14,13,'in_stock',100.0);
INSERT INTO "inventory" VALUES(65,14,14,'low_stock',50.0);
INSERT INTO "inventory" VALUES(66,14,19,'in_stock',105.0);
INSERT INTO "inventory" VALUES(67,15,3,'in_stock',20.0);
INSERT INTO "inventory" VALUES(68,15,12,'in_stock',40.0);
INSERT INTO "inventory" VALUES(69,15,10,'low_stock',20.0);
INSERT INTO "inventory" VALUES(70,15,21,'in_stock',35.0);
INSERT INTO "inventory" VALUES(71,16,1,'in_stock',30.0);
INSERT INTO "inventory" VALUES(72,16,11,'in_stock',125.0);
INSERT INTO "inventory" VALUES(73,16,7,'in_stock',25.0);
INSERT INTO "inventory" VALUES(74,16,20,'in_stock',170.0);
INSERT INTO "inventory" VALUES(75,17,6,'in_stock',80.0);
INSERT INTO "inventory" VALUES(76,17,9,'in_stock',35.0);
INSERT INTO "inventory" VALUES(77,17,22,'in_stock',30.0);
INSERT INTO "inventory" VALUES(78,18,2,'low_stock',100.0);
INSERT INTO "inventory" VALUES(79,18,1,'in_stock',30.0);
INSERT INTO "inventory" VALUES(80,18,18,'in_stock',170.0);
CREATE INDEX idx_inventory_medicine ON inventory(medicine_id);
CREATE INDEX idx_inventory_store ON inventory(store_id);
CREATE INDEX idx_stores_city ON stores(city_id);
CREATE INDEX idx_aliases_medicine ON medicine_aliases(medicine_id);
COMMIT;

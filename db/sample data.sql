-- ================================
-- Seed Data: 5 Silly Romance Books
-- (Works with the schema we created)
-- ================================

-- ---------- BOOKS ----------
INSERT INTO books (isbn13, title, subtitle, series_id, series_order, pub_date, publisher, page_count, language_code, description, rating_avg, rating_count, extras)
VALUES
('9780000000001','Love in the Produce Aisle','A Small-Town Grocery Romance',NULL,NULL,'2021-05-12','Lettuce Press',NULL,'en','A grumpy store manager and a sunshine-y dietitian fall in love between the cucumbers and cantaloupes.',3.9,157,'{}'),
('9780000000002','Cowboys & Cupcakes','Saddle Up for Love',NULL,NULL,'2019-02-14','Sugarhoof Publishing',NULL,'en','A ranch cowboy with a sweet tooth falls for the fiery new cupcake baker in town.',4.2,742,'{}'),
('9780000000003','Vampire Accountant: Blood Is Money','An Urban Fantasy Romance',NULL,NULL,'2022-10-31','Midnight Ledger Press',NULL,'en','He files taxes by day and drinks blood by night—until a witch client sweeps him off his undead feet.',4.5,1284,'{}'),
('9780000000004','Ski Lodge Shenanigans','A Slopeside Holiday Romance',NULL,NULL,'2020-12-01','Powder Kiss Publishing',NULL,'en','Two rivals are snowed in at a ski lodge over Christmas and must share one tiny bunkroom.',4.0,329,'{}'),
('9780000000005','Alien Barista of Love','Extra Shot of Romance',NULL,NULL,'2023-07-04','Cosmic Coffeehouse',NULL,'en','A lonely alien hiding as a barista discovers that the human regular who orders oat milk lattes might just be his soulmate.',4.7,523,'{}')
ON CONFLICT (isbn13) DO NOTHING;

-- ---------- PROFESSIONS ----------
INSERT INTO professions (name, aliases) VALUES
('Grocer','[]'),
('Nutritionist','[]'),
('Rancher','[]'),
('Pastry Chef','[]'),
('Accountant','[]'),
('Boutique Owner','[]'),
('Ski Instructor','[]'),
('Travel Writer','[]'),
('Barista','[]'),
('Designer','[]')
ON CONFLICT (name) DO NOTHING;

-- ---------- PERSONALITIES ----------
INSERT INTO personalities (name, axis, aliases) VALUES
('grumpy','grumpy/sunshine','[]'),
('sunshine','grumpy/sunshine','[]'),
('rugged',NULL,'[]'),
('bubbly',NULL,'[]'),
('dry humor',NULL,'[]'),
('chaotic good',NULL,'[]'),
('cocky',NULL,'[]'),
('independent',NULL,'[]'),
('curious',NULL,'[]')
ON CONFLICT (name) DO NOTHING;

-- ---------- SETTINGS ----------
INSERT INTO settings (name, place_type, region, era) VALUES
('Small-town Iowa','small_town','Iowa','contemporary'),
('Ranch Town, Texas','small_town','Texas','contemporary'),
('Chicago','city','Illinois','contemporary'),
('Colorado Ski Lodge','resort','Colorado','holiday'),
('Portland Coffee Shop','coffee_shop','Oregon','contemporary')
ON CONFLICT (name, COALESCE(place_type,''), COALESCE(region,''), COALESCE(era,'')) DO NOTHING;

-- ---------- TROPES ----------
INSERT INTO tropes (name, aliases) VALUES
('Grumpy/Sunshine','[]'),
('Workplace Romance','[]'),
('Foodie Fun','[]'),
('Opposites Attract','[]'),
('Small-Town Romance','[]'),
('Food & Love','[]'),
('Paranormal Romance','[]'),
('Workplace Hijinks','[]'),
('Magical Mishaps','[]'),
('Forced Proximity','[]'),
('Enemies-to-Lovers','[]'),
('Holiday Romance','[]'),
('Secret Identity','[]'),
('Sci-Fi Romance','[]'),
('Coffee Shop Meet-Cute','[]')
ON CONFLICT (name) DO NOTHING;

-- ---------- TAGS (keywords) ----------
-- name, slug, type, is_canonical
INSERT INTO tags (name, slug, type, is_canonical, aliases) VALUES
('small_town','small_town','world',TRUE,'[]'),
('grocery','grocery','world',TRUE,'[]'),
('foodie','foodie','vibe',TRUE,'[]'),
('contemporary','contemporary','era',TRUE,'[]'),
('cowboy','cowboy','creature|role',TRUE,'[]'),
('western','western','genre',TRUE,'[]'),
('baking','baking','vibe',TRUE,'[]'),
('vampire','vampire','creature',TRUE,'[]'),
('witch','witch','creature',TRUE,'[]'),
('urban_fantasy','urban_fantasy','subgenre',TRUE,'[]'),
('paranormal','paranormal','subgenre',TRUE,'[]'),
('office_romance','office_romance','subgenre',TRUE,'[]'),
('christmas','christmas','era|holiday',TRUE,'[]'),
('snowed_in','snowed_in','trope|situation',TRUE,'[]'),
('ski','ski','world',TRUE,'[]'),
('colorado','colorado','world',TRUE,'[]'),
('holiday','holiday','vibe',TRUE,'[]'),
('alien','alien','creature',TRUE,'[]'),
('sci_fi','sci_fi','genre',TRUE,'[]'),
('coffee_shop','coffee_shop','world',TRUE,'[]'),
('quirky','quirky','vibe',TRUE,'[]')
ON CONFLICT (slug) DO NOTHING;

-- ---------- CHARACTERS ----------
INSERT INTO characters (isbn13, name, role, gender, age) VALUES
('9780000000001','Hank','hero',NULL,NULL),
('9780000000001','Clara','heroine',NULL,NULL),
('9780000000002','Luke','hero',NULL,NULL),
('9780000000002','Daisy','heroine',NULL,NULL),
('9780000000003','Mortimer','hero',NULL,NULL),
('9780000000003','Hazel','heroine',NULL,NULL),
('9780000000004','Jason','hero',NULL,NULL),
('9780000000004','Emily','heroine',NULL,NULL),
('9780000000005','Zorlak','hero',NULL,NULL),
('9780000000005','Mia','heroine',NULL,NULL);

-- ---------- CHARACTER ↔ PROFESSION ----------
-- (Use subselects to resolve FK ids by natural keys)
INSERT INTO character_professions (character_id, profession_id) VALUES
((SELECT id FROM characters WHERE isbn13='9780000000001' AND name='Hank'), (SELECT id FROM professions WHERE name='Grocer')),
((SELECT id FROM characters WHERE isbn13='9780000000001' AND name='Clara'), (SELECT id FROM professions WHERE name='Nutritionist')),
((SELECT id FROM characters WHERE isbn13='9780000000002' AND name='Luke'), (SELECT id FROM professions WHERE name='Rancher')),
((SELECT id FROM characters WHERE isbn13='9780000000002' AND name='Daisy'), (SELECT id FROM professions WHERE name='Pastry Chef')),
((SELECT id FROM characters WHERE isbn13='9780000000003' AND name='Mortimer'), (SELECT id FROM professions WHERE name='Accountant')),
((SELECT id FROM characters WHERE isbn13='9780000000003' AND name='Hazel'), (SELECT id FROM professions WHERE name='Boutique Owner')),
((SELECT id FROM characters WHERE isbn13='9780000000004' AND name='Jason'), (SELECT id FROM professions WHERE name='Ski Instructor')),
((SELECT id FROM characters WHERE isbn13='9780000000004' AND name='Emily'), (SELECT id FROM professions WHERE name='Travel Writer')),
((SELECT id FROM characters WHERE isbn13='9780000000005' AND name='Zorlak'), (SELECT id FROM professions WHERE name='Barista')),
((SELECT id FROM characters WHERE isbn13='9780000000005' AND name='Mia'), (SELECT id FROM professions WHERE name='Designer'));

-- ---------- CHARACTER ↔ PERSONALITY ----------
INSERT INTO character_personalities (character_id, personality_id) VALUES
((SELECT id FROM characters WHERE isbn13='9780000000001' AND name='Hank'), (SELECT id FROM personalities WHERE name='grumpy')),
((SELECT id FROM characters WHERE isbn13='9780000000001' AND name='Clara'), (SELECT id FROM personalities WHERE name='sunshine')),
((SELECT id FROM characters WHERE isbn13='9780000000002' AND name='Luke'), (SELECT id FROM personalities WHERE name='rugged')),
((SELECT id FROM characters WHERE isbn13='9780000000002' AND name='Daisy'), (SELECT id FROM personalities WHERE name='bubbly')),
((SELECT id FROM characters WHERE isbn13='9780000000003' AND name='Mortimer'), (SELECT id FROM personalities WHERE name='dry humor')),
((SELECT id FROM characters WHERE isbn13='9780000000003' AND name='Hazel'), (SELECT id FROM personalities WHERE name='chaotic good')),
((SELECT id FROM characters WHERE isbn13='9780000000004' AND name='Jason'), (SELECT id FROM personalities WHERE name='cocky')),
((SELECT id FROM characters WHERE isbn13='9780000000004' AND name='Emily'), (SELECT id FROM personalities WHERE name='independent')),
((SELECT id FROM characters WHERE isbn13='9780000000005' AND name='Zorlak'), (SELECT id FROM personalities WHERE name='curious'));

-- ---------- BOOK ↔ SETTINGS ----------
INSERT INTO book_settings (isbn13, setting_id) VALUES
('9780000000001', (SELECT id FROM settings WHERE name='Small-town Iowa' AND place_type='small_town' AND region='Iowa' AND era='contemporary')),
('9780000000002', (SELECT id FROM settings WHERE name='Ranch Town, Texas' AND place_type='small_town' AND region='Texas' AND era='contemporary')),
('9780000000003', (SELECT id FROM settings WHERE name='Chicago' AND place_type='city' AND region='Illinois' AND era='contemporary')),
('9780000000004', (SELECT id FROM settings WHERE name='Colorado Ski Lodge' AND place_type='resort' AND region='Colorado' AND era='holiday')),
('9780000000005', (SELECT id FROM settings WHERE name='Portland Coffee Shop' AND place_type='coffee_shop' AND region='Oregon' AND era='contemporary'));

-- ---------- BOOK ↔ TROPES ----------
INSERT INTO book_tropes (isbn13, trope_id) VALUES
-- Book 1
('9780000000001', (SELECT id FROM tropes WHERE name='Grumpy/Sunshine')),
('9780000000001', (SELECT id FROM tropes WHERE name='Workplace Romance')),
('9780000000001', (SELECT id FROM tropes WHERE name='Foodie Fun')),
-- Book 2
('9780000000002', (SELECT id FROM tropes WHERE name='Opposites Attract')),
('9780000000002', (SELECT id FROM tropes WHERE name='Small-Town Romance')),
('9780000000002', (SELECT id FROM tropes WHERE name='Food & Love')),
-- Book 3
('9780000000003', (SELECT id FROM tropes WHERE name='Paranormal Romance')),
('9780000000003', (SELECT id FROM tropes WHERE name='Workplace Hijinks')),
('9780000000003', (SELECT id FROM tropes WHERE name='Magical Mishaps')),
-- Book 4
('9780000000004', (SELECT id FROM tropes WHERE name='Forced Proximity')),
('9780000000004', (SELECT id FROM tropes WHERE name='Enemies-to-Lovers')),
('9780000000004', (SELECT id FROM tropes WHERE name='Holiday Romance')),
-- Book 5
('9780000000005', (SELECT id FROM tropes WHERE name='Secret Identity')),
('9780000000005', (SELECT id FROM tropes WHERE name='Sci-Fi Romance')),
('9780000000005', (SELECT id FROM tropes WHERE name='Coffee Shop Meet-Cute'));

-- ---------- BOOK ↔ TAGS ----------
INSERT INTO book_tags (isbn13, tag_id, confidence, source) VALUES
-- Book 1 tags
('9780000000001', (SELECT id FROM tags WHERE slug='small_town'), NULL, 'seed'),
('9780000000001', (SELECT id FROM tags WHERE slug='grocery'), NULL, 'seed'),
('9780000000001', (SELECT id FROM tags WHERE slug='foodie'), NULL, 'seed'),
('9780000000001', (SELECT id FROM tags WHERE slug='contemporary'), NULL, 'seed'),

-- Book 2 tags
('9780000000002', (SELECT id FROM tags WHERE slug='cowboy'), NULL, 'seed'),
('9780000000002', (SELECT id FROM tags WHERE slug='western'), NULL, 'seed'),
('9780000000002', (SELECT id FROM tags WHERE slug='baking'), NULL, 'seed'),
('9780000000002', (SELECT id FROM tags WHERE slug='foodie'), NULL, 'seed'),
('9780000000002', (SELECT id FROM tags WHERE slug='small_town'), NULL, 'seed'),

-- Book 3 tags
('9780000000003', (SELECT id FROM tags WHERE slug='vampire'), NULL, 'seed'),
('9780000000003', (SELECT id FROM tags WHERE slug='witch'), NULL, 'seed'),
('9780000000003', (SELECT id FROM tags WHERE slug='urban_fantasy'), NULL, 'seed'),
('9780000000003', (SELECT id FROM tags WHERE slug='paranormal'), NULL, 'seed'),
('9780000000003', (SELECT id FROM tags WHERE slug='office_romance'), NULL, 'seed'),

-- Book 4 tags
('9780000000004', (SELECT id FROM tags WHERE slug='christmas'), NULL, 'seed'),
('9780000000004', (SELECT id FROM tags WHERE slug='snowed_in'), NULL, 'seed'),
('9780000000004', (SELECT id FROM tags WHERE slug='ski'), NULL, 'seed'),
('9780000000004', (SELECT id FROM tags WHERE slug='colorado'), NULL, 'seed'),
('9780000000004', (SELECT id FROM tags WHERE slug='holiday'), NULL, 'seed'),

-- Book 5 tags
('9780000000005', (SELECT id FROM tags WHERE slug='alien'), NULL, 'seed'),
('9780000000005', (SELECT id FROM tags WHERE slug='sci_fi'), NULL, 'seed'),
('9780000000005', (SELECT id FROM tags WHERE slug='coffee_shop'), NULL, 'seed'),
('9780000000005', (SELECT id FROM tags WHERE slug='quirky'), NULL, 'seed'),
('9780000000005', (SELECT id FROM tags WHERE slug='contemporary'), NULL, 'seed');

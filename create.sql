PRAGMA FOREIGN_KEYS = ON;

-- Table: categories
CREATE TABLE IF NOT EXISTS categories (
    category_id INTEGER PRIMARY KEY AUTOINCREMENT,
    category_name TEXT NOT NULL UNIQUE
);

-- Table: parts
CREATE TABLE IF NOT EXISTS parts (
    part_id INTEGER PRIMARY KEY AUTOINCREMENT,
    part_name TEXT NOT NULL,
    category_id INTEGER NOT NULL,
    price REAL NOT NULL,
    image_url TEXT NOT NULL DEFAULT '/statics/images/default-part.png',
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- Updated inventory table
CREATE TABLE IF NOT EXISTS inventory (
    part_id INTEGER PRIMARY KEY,
    quantity INTEGER NOT NULL DEFAULT 0,
    reserved INTEGER NOT NULL DEFAULT 0, -- NEW COLUMN
    FOREIGN KEY (part_id) REFERENCES parts(part_id)
);

-- Table: users
CREATE TABLE IF NOT EXISTS users (
    user_id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT NOT NULL UNIQUE,
    password TEXT NOT NULL,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS orders (
    order_id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    user_order_number INTEGER NOT NULL,
    FOREIGN KEY (username) REFERENCES users(username)
);

CREATE TABLE IF NOT EXISTS order_details (
    detail_id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INTEGER NOT NULL,
    part_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (part_id) REFERENCES parts(part_id)
);

-- Insert categories
INSERT  INTO categories (category_name) VALUES
('CPU'), ('GPU'), ('Motherboard'), ('RAM'), ('Storage'),
('PSU'), ('Cooler'), ('Monitor'), ('Keyboard'), ('Mouse'),('Specialty Items');

-- Insert parts (corrected paths and filenames)
INSERT INTO parts (part_name, category_id, price, image_url) VALUES
-- CPU
('Intel Core i9-13900K', 1, 580.00, '/statics/images/CPU/Intel9thGenCore.jpg'),
('AMD Ryzen 9 7950X', 1, 700.00, '/statics/images/CPU/Ryzen9_7950X.jpg'),
('Intel Core i5-13600K', 1, 320.00, '/statics/images/CPU/IntelCorei5.jpg'),
('AMD Ryzen 5 7600X', 1, 250.00, '/statics/images/CPU/AMD5Ryzen.jpg'),
('Intel Core i3-12100F', 1, 100.00, '/statics/images/CPU/Intel3.jpg'),
-- GPU
('NVIDIA GeForce RTX 4090 (Founders Edition)', 2, 1600.00, '/statics/images/GPU/RTX4090Founders.jpeg'),
('AMD Radeon RX 7900 XTX', 2, 1000.00, '/statics/images/GPU/ASUS_Radeon_7900.jpg'),
('NVIDIA GeForce RTX 3060 Ti', 2, 400.00, '/statics/images/GPU/RTX3060Ti.jpg'),
('AMD Radeon RX 6600 XT', 2, 300.00, '/statics/images/GPU/Radeon_6600XT.jpg'),
('Intel Arc A750', 2, 250.00, '/statics/images/GPU/Intel_Arc.jpg'),
-- Motherboard
('ASUS ROG Maximus Z790 Hero', 3, 600.00, '/statics/images/Motherboard/ASUS_ROG_Maximus_Z790_Hero.png'),
('MSI MAG B550 Tomahawk', 3, 170.00, '/statics/images/Motherboard/MSI_MAG_B550_Tomahawk.png'),
('Gigabyte Z690 AORUS Ultra', 3, 300.00, '/statics/images/Motherboard/Gigabyte_Z690_AORUS_Ultra.jpg'),
('ASRock B660M Pro RS', 3, 120.00, '/statics/images/Motherboard/ASRock_B660M_Pro_RS.jpg'),
('Biostar B450MH', 3, 70.00, '/statics/images/Motherboard/Biostar_B450MH.jpg'),
-- RAM
('Corsair Vengeance RGB Pro 32GB (2x16GB) DDR4-3600', 4, 130.00, '/statics/images/RAM/Corsair_Vengeance_RGB_Pro_32GB.jpg'),
('G.Skill Trident Z Neo 32GB (2x16GB) DDR4-3200', 4, 140.00, '/statics/images/RAM/G_Skill_Trident_Z_Neo_32GB.webp'),
('Crucial Ballistix 16GB (2x8GB) DDR4-3000', 4, 70.00, '/statics/images/RAM/Crucial_Ballistix_16GB.jpg'),
('Kingston Fury Beast 64GB (2x32GB) DDR5-5200', 4, 300.00, '/statics/images/RAM/Kingston_Fury_Beast_64GB.jpg'),
('TeamGroup T-Force Vulcan Z 16GB (2x8GB) DDR4-3200', 4, 50.00, '/statics/images/RAM/TeamGroup_T-Force_Vulcan_Z_16GB.jpg'),
-- Storage
('Samsung 980 Pro 1TB NVMe SSD', 5, 100.00, '/statics/images/Storage/Samsung_980_Pro_1TB.jpg'),
('Western Digital Black SN850X 2TB NVMe SSD', 5, 150.00, '/statics/images/Storage/WD_SN850X_2TB.jpg'),
('Seagate Barracuda 2TB 7200RPM HDD', 5, 60.00, '/statics/images/Storage/Seagate_Barracuda_2TB.webp'),
('Crucial MX500 1TB SATA SSD', 5, 70.00, '/statics/images/Storage/Crucial_MX500_1TB.avif'),
('Kingston A2000 500GB NVMe SSD', 5, 50.00, '/statics/images/Storage/Kingston_A2000_500GB.jpg'),
-- PSU
('Corsair RM850x (850W, 80+ Gold)', 6, 130.00, '/statics/images/PSU/Corsair_RM850x.jpg'),
('EVGA SuperNOVA 750 G6 (750W, 80+ Gold)', 6, 110.00, '/statics/images/PSU/EVGA_SuperNOVA_750_G6.jpg'),
('Seasonic FOCUS GX-650 (650W, 80+ Gold)', 6, 100.00, '/statics/images/PSU/Seasonic_FOCUS_GX-650.jpg'),
('Thermaltake Toughpower GF1 750W (80+ Gold)', 6, 90.00, '/statics/images/PSU/Thermaltake_Toughpower_GF1_750W.jpg'),
('Cooler Master MWE 500W (80+ White)', 6, 50.00, '/statics/images/PSU/Cooler_Master_MWE_500W.jpg'),
-- Cooler
('Noctua NH-D15 (Air Cooler)', 7, 110.00, '/statics/images/Cooler/Noctua_NH_D15.jpg'),
('Corsair iCUE H150i Elite Capellix (360mm AIO)', 7, 180.00, '/statics/images/Cooler/Corsair_iCUE_H150i_Elite_Capellix.jpg'),
('Cooler Master Hyper 212 EVO (Air Cooler)', 7, 50.00, '/statics/images/Cooler/Cooler_Master_Hyper_212_EVO.jpg'),
('NZXT Kraken X63 (280mm AIO)', 7, 150.00, '/statics/images/Cooler/NZXT_Kraken_X63.jpg'),
('be quiet! Dark Rock Pro 4 (Air Cooler)', 7, 90.00, '/statics/images/Cooler/be_quiet_Dark_Rock_Pro_4.jpg'),
-- Monitor
('LG UltraGear 27GP950-B (27", 4K, 144Hz)', 8, 800.00, '/statics/images/Monitor/LG_UltraGear_27GP950-B.jpg'),
('ASUS TUF Gaming VG279Q (27", 1080p, 144Hz)', 8, 200.00, '/statics/images/Monitor/ASUS_TUF_VG279Q.jpg'),
('Dell UltraSharp U2723QE (27", 4K, 60Hz)', 8, 600.00, '/statics/images/Monitor/Dell_UltraSharp_U2723QE.jpg'),
('AOC C24G1 (24", 1080p, 144Hz, Curved)', 8, 150.00, '/statics/images/Monitor/AOC_C24G1.jpg'),
('Samsung Odyssey G9 (49", 5120x1440, 240Hz, Curved)', 8, 1200.00, '/statics/images/Monitor/Samsung_Odyssey_G9.jpg'),
-- Keyboard
('Corsair K95 RGB Platinum XT (Mechanical)', 9, 200.00, '/statics/images/Keyboard/Corsair_K95_RGB_Platinum_XT.jpg'),
('Logitech G Pro X (Mechanical, Hot-Swappable)', 9, 150.00, '/statics/images/Keyboard/Logitech_G_Pro_X.webp'),
('Keychron K6 (Wireless Mechanical)', 9, 80.00, '/statics/images/Keyboard/Keychron_K6.jpg'),
('Razer Huntsman Mini (60% Mechanical)', 9, 120.00, '/statics/images/Keyboard/Razer_Huntsman_Mini.jpg'),
('Redragon K552 (Mechanical, Budget)', 9, 40.00, '/statics/images/Keyboard/Redragon_K552.jpg'),
-- Mouse
('Logitech G Pro X Superlight 2', 10, 150.00, '/statics/images/Mouse/Logitech_G_Pro_X_Superlight_2.jpg'),
('Razer DeathAdder V3 Pro', 10, 140.00, '/statics/images/Mouse/Razer_DeathAdder_V3_Pro.jpg'),
('SteelSeries Rival 5', 10, 60.00, '/statics/images/Mouse/SteelSeries_Rival_5.png'),
('Corsair Katar Elite Wireless', 10, 80.00, '/statics/images/Mouse/Corsair_Katar_Elite_Wireless.jpg'),
('HyperX Pulsefire Haste', 10, 50.00, '/statics/images/Mouse/HyperX_Pulsefire_Haste.jpg'),
--Funsies
('World War II Cannon', 11, 99999999.99, '/statics/images/cannon.jpg'),
('A Dollar Bill', 11, 1.1, '/statics/images/dollar.jpg'),
('Nothing', 11, 5, '/statics/images/nothing.jpg'),
('Malicious Orb', 11, 12.75, '/statics/images/orbintime.webp'),
('The Secret to Happiness', 11, 0.0, '/statics/images/outstock.jpg');


INSERT  INTO inventory (part_id, quantity, reserved) VALUES
(1, 10, 0), (2, 15, 0), (3, 8, 0), (4, 12, 0), (5, 15, 0),
(6, 3, 0), (7, 7, 0), (8, 10, 0), (9, 11, 0), (10, 4, 0),
(11, 9, 0), (12, 9, 0), (13, 5, 0), (14, 7, 0), (15, 10, 0),
(16, 8, 0), (17, 6, 0), (18, 12, 0), (19, 4, 0), (20, 9, 0),
(21, 9, 0), (22, 5, 0), (23, 10, 0), (24, 8, 0), (25, 6, 0),
(26, 4, 0), (27, 7, 0), (28, 9, 0), (29, 5, 0), (30, 8, 0),
(31, 6, 0), (32, 10, 0), (33, 7, 0), (34, 5, 0), (35, 9, 0),
(36, 8, 0), (37, 6, 0), (38, 10, 0), (39, 7, 0), (40, 5, 0),
(41, 9, 0), (42, 6, 0), (43, 12, 0), (44, 7, 0), (45, 10, 0),
(46, 5, 0), (47, 8, 0), (48, 13, 0), (49, 9, 0), (50, 7, 0),
(51, 99, 0),(52,99,0),(53,99,0),(54,99,0),(55,0,0);

INSERT INTO users (username, password, first_name, last_name) VALUES
('testuser', 'testpass', 'Test', 'User');



-- =============================================================================
-- p_mechanic - manual database install (OPTIONAL)
--
-- The resource creates and updates every table below by itself on start. Only run
-- this file when that does not work on your server (e.g. the database user has no
-- CREATE / ALTER rights). Safe to run more than once: nothing is dropped and
-- existing tables are left as they are.
-- =============================================================================

-- ----- tablet --------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_parts` (
    `id` VARCHAR(50) NOT NULL PRIMARY KEY,
    `stock` INT NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_orders` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `items` TEXT NOT NULL,
    `items_data` LONGTEXT NOT NULL,
    `total` INT NOT NULL,
    `status` VARCHAR(20) NOT NULL DEFAULT 'pending',
    `delivery_at` BIGINT NOT NULL DEFAULT 0,
    `author` VARCHAR(100) NOT NULL DEFAULT '',
    `date` VARCHAR(20) NOT NULL,
    `delivery` VARCHAR(20) NOT NULL DEFAULT 'delivery',
    `location` VARCHAR(50) NOT NULL DEFAULT '',
    `job` VARCHAR(50) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_workorders` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `customer` VARCHAR(100) NOT NULL,
    `vehicle` VARCHAR(100) NOT NULL DEFAULT '',
    `plate` VARCHAR(20) NOT NULL DEFAULT '',
    `description` TEXT,
    `status` VARCHAR(20) NOT NULL DEFAULT 'new',
    `date` VARCHAR(20) NOT NULL,
    `job` VARCHAR(50) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_invoices` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `customer` VARCHAR(100) NOT NULL,
    `customer_id` INT NOT NULL DEFAULT 0,
    `plate` VARCHAR(20) NOT NULL DEFAULT '',
    `amount` INT NOT NULL,
    `description` TEXT,
    `items` LONGTEXT NOT NULL,
    `status` VARCHAR(20) NOT NULL DEFAULT 'pending',
    `author` VARCHAR(100) NOT NULL DEFAULT '',
    `date` VARCHAR(20) NOT NULL,
    `society_target` VARCHAR(50) NOT NULL DEFAULT '',
    `mechanic_signature` LONGTEXT NULL,
    `client_signature` LONGTEXT NULL,
    `customer_identifier` VARCHAR(60) NOT NULL DEFAULT '',
    `job` VARCHAR(50) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_transactions` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `type` VARCHAR(20) NOT NULL,
    `label` VARCHAR(255) NOT NULL,
    `amount` INT NOT NULL,
    `author` VARCHAR(100) NOT NULL DEFAULT '',
    `date` VARCHAR(20) NOT NULL,
    `job` VARCHAR(50) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_dyno` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `plate` VARCHAR(20) NOT NULL,
    `model` VARCHAR(60) NOT NULL DEFAULT '',
    `power` INT NOT NULL,
    `torque` INT NOT NULL,
    `topspeed` INT NOT NULL,
    `accel` FLOAT NOT NULL,
    `date` VARCHAR(20) NOT NULL,
    `job` VARCHAR(50) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_inspections` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `customer` VARCHAR(100) NOT NULL,
    `vehicle` VARCHAR(100) NOT NULL DEFAULT '',
    `plate` VARCHAR(20) NOT NULL DEFAULT '',
    `mileage` INT NOT NULL DEFAULT 0,
    `mechanic` VARCHAR(100) NOT NULL DEFAULT '',
    `entries` LONGTEXT NOT NULL,
    `recommendations` TEXT,
    `result` VARCHAR(20) NOT NULL DEFAULT 'positive',
    `date` VARCHAR(20) NOT NULL,
    `job` VARCHAR(50) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_intakes` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `customer` VARCHAR(100) NOT NULL,
    `vehicle` VARCHAR(100) NOT NULL DEFAULT '',
    `plate` VARCHAR(20) NOT NULL DEFAULT '',
    `mileage` INT NOT NULL DEFAULT 0,
    `fuel` INT NOT NULL DEFAULT 0,
    `reported` TEXT,
    `damages` TEXT,
    `items_in_vehicle` TEXT,
    `mechanic` VARCHAR(100) NOT NULL DEFAULT '',
    `mechanic_signature` LONGTEXT NULL,
    `client_signature` LONGTEXT NULL,
    `date` VARCHAR(20) NOT NULL,
    `job` VARCHAR(50) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- per-grade permissions -----------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_permissions` (
    `job` VARCHAR(50) NOT NULL,
    `grade` INT NOT NULL,
    `permissions` LONGTEXT NOT NULL,
    `modifiedBy` VARCHAR(100) NOT NULL DEFAULT '',
    `timestamp` BIGINT NOT NULL DEFAULT 0,
    PRIMARY KEY (`job`, `grade`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- tuning ----------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_projects` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(40) NOT NULL,
    `owner` VARCHAR(60) NOT NULL,
    `items` LONGTEXT NOT NULL,
    `date` VARCHAR(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_tuning_orders` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `location` VARCHAR(50) NOT NULL,
    `customer` VARCHAR(100) NOT NULL,
    `customer_identifier` VARCHAR(60) NOT NULL,
    `vehicle` VARCHAR(100) NOT NULL DEFAULT '',
    `plate` VARCHAR(20) NOT NULL DEFAULT '',
    `items` LONGTEXT NOT NULL,
    `subtotal` INT NOT NULL,
    `labor` INT NOT NULL,
    `total` INT NOT NULL,
    `status` VARCHAR(20) NOT NULL DEFAULT 'pending',
    `mechanic` VARCHAR(100) NOT NULL DEFAULT '',
    `signature` LONGTEXT NULL,
    `date` VARCHAR(20) NOT NULL,
    `job` VARCHAR(50) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_chameleon` (
    `plate` VARCHAR(12) NOT NULL PRIMARY KEY,
    `colors` VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_stance` (
    `plate` VARCHAR(12) NOT NULL PRIMARY KEY,
    `data` TEXT NOT NULL,
    `date` VARCHAR(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_neon` (
    `plate` VARCHAR(12) NOT NULL PRIMARY KEY,
    `enabled` TINYINT NOT NULL DEFAULT 0,
    `r` INT NOT NULL DEFAULT 255,
    `g` INT NOT NULL DEFAULT 0,
    `b` INT NOT NULL DEFAULT 60,
    `side_l` TINYINT NOT NULL DEFAULT 1,
    `side_r` TINYINT NOT NULL DEFAULT 1,
    `side_f` TINYINT NOT NULL DEFAULT 1,
    `side_b` TINYINT NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- performance: ECU, engine swaps, nitrous -----------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_ecu` (
    `plate` VARCHAR(12) NOT NULL PRIMARY KEY,
    `stage` INT NOT NULL DEFAULT 1,
    `pops` TINYINT NOT NULL DEFAULT 0,
    `intensity` INT NOT NULL DEFAULT 2,
    `flames` TINYINT NOT NULL DEFAULT 0,
    `flame_color` VARCHAR(16) NOT NULL DEFAULT '',
    `map` LONGTEXT NULL,
    `gain` FLOAT NULL,
    `risk` INT NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- workshop PC: saved ECU map files and the notepad (per business) -----------

CREATE TABLE IF NOT EXISTS `p_mechanic_ecu_files` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `job` VARCHAR(60) NOT NULL,
    `name` VARCHAR(40) NOT NULL,
    `plate` VARCHAR(12) NOT NULL DEFAULT '',
    `author` VARCHAR(60) NOT NULL DEFAULT '',
    `date` VARCHAR(20) NOT NULL,
    `map` TEXT NOT NULL,
    INDEX `job` (`job`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_pc_notes` (
    `job` VARCHAR(60) NOT NULL PRIMARY KEY,
    `text` TEXT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_engineswap` (
    `plate` VARCHAR(12) NOT NULL PRIMARY KEY,
    `engine` VARCHAR(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_nitro` (
    `plate` VARCHAR(12) NOT NULL PRIMARY KEY,
    `level` FLOAT NOT NULL DEFAULT 100.0,
    `shot` VARCHAR(8) NOT NULL DEFAULT '100'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- maintenance (service history per vehicle) ----------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_maintenance` (
    `plate` VARCHAR(12) NOT NULL PRIMARY KEY,
    `last_oil` INT NOT NULL DEFAULT 0,
    `last_brakes` INT NOT NULL DEFAULT 0,
    `last_engine` INT NOT NULL DEFAULT 0,
    `ceramic` TINYINT(1) NOT NULL DEFAULT 0,
    `last_trans` INT NOT NULL DEFAULT 0,
    `last_tyres` INT NOT NULL DEFAULT 0,
    `last_battery` INT NOT NULL DEFAULT 0,
    `last_coolant` INT NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- company fleet (flatbeds) ----------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_fleet` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `job` VARCHAR(50) NOT NULL,
    `model` VARCHAR(60) NOT NULL,
    `plate` VARCHAR(12) NOT NULL UNIQUE,
    `props` LONGTEXT NOT NULL,
    `stored` TINYINT(1) NOT NULL DEFAULT 1,
    `purchased_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- autoreorder -----------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_reorder_settings` (
    `job` VARCHAR(50) NOT NULL PRIMARY KEY,
    `enabled` TINYINT NOT NULL DEFAULT 0,
    `budget` INT NOT NULL DEFAULT 0,
    `spent` INT NOT NULL DEFAULT 0,
    `day` VARCHAR(10) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_reorder` (
    `job` VARCHAR(50) NOT NULL,
    `part` VARCHAR(50) NOT NULL,
    `min_stock` INT NOT NULL,
    `target` INT NOT NULL,
    PRIMARY KEY (`job`, `part`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- carculture ------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_drag_times` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `strip` VARCHAR(32) NOT NULL,
    `plate` VARCHAR(12) NOT NULL,
    `model` BIGINT NOT NULL DEFAULT 0,
    `label` VARCHAR(60) NOT NULL DEFAULT '',
    `et` DECIMAL(6,3) NOT NULL,
    `trap` DECIMAL(6,2) NOT NULL,
    `rt` DECIMAL(5,3) NOT NULL,
    `sixty` DECIMAL(5,3) NOT NULL,
    `eighth` DECIMAL(6,3) NOT NULL,
    `date` VARCHAR(20) NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `strip_plate` (`strip`, `plate`),
    KEY `strip_et` (`strip`, `et`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- contracts -------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_contracts` (
    `id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `job` VARCHAR(50) NOT NULL,
    `company` VARCHAR(50) NOT NULL,
    `status` VARCHAR(20) NOT NULL DEFAULT 'active',
    `discount` INT NOT NULL DEFAULT 0,
    `weekly_limit` INT NOT NULL DEFAULT 0,
    `spent` INT NOT NULL DEFAULT 0,
    `period_start` BIGINT NOT NULL DEFAULT 0,
    `signed_by` VARCHAR(100) NOT NULL DEFAULT '',
    `date` VARCHAR(20) NOT NULL DEFAULT '',
    KEY `job` (`job`),
    KEY `company` (`company`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_contract_bills` (
    `id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `contract` INT NOT NULL,
    `plate` VARCHAR(12) NOT NULL DEFAULT '',
    `description` VARCHAR(120) NOT NULL DEFAULT '',
    `list_amount` INT NOT NULL DEFAULT 0,
    `amount` INT NOT NULL DEFAULT 0,
    `author` VARCHAR(100) NOT NULL DEFAULT '',
    `date` VARCHAR(20) NOT NULL DEFAULT '',
    KEY `contract` (`contract`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- customerapp -----------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_bookings` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `job` VARCHAR(50) NOT NULL,
    `customer` VARCHAR(100) NOT NULL,
    `customer_identifier` VARCHAR(60) NOT NULL,
    `vehicle` VARCHAR(100) NOT NULL DEFAULT '',
    `plate` VARCHAR(20) NOT NULL DEFAULT '',
    `note` VARCHAR(255) NOT NULL DEFAULT '',
    `slot` BIGINT NOT NULL,
    `status` VARCHAR(20) NOT NULL DEFAULT 'pending',
    `handled_by` VARCHAR(100) NOT NULL DEFAULT '',
    `location` VARCHAR(50) NOT NULL DEFAULT '',
    `created_at` BIGINT NOT NULL DEFAULT 0,
    INDEX `job_slot` (`job`, `slot`),
    INDEX `customer` (`customer_identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- estimates -------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_estimates` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `job` VARCHAR(50) NOT NULL,
    `customer` VARCHAR(100) NOT NULL,
    `customer_identifier` VARCHAR(60) NOT NULL DEFAULT '',
    `vehicle` VARCHAR(100) NOT NULL DEFAULT '',
    `plate` VARCHAR(20) NOT NULL,
    `class` TINYINT NOT NULL DEFAULT 0,
    `owned` TINYINT NOT NULL DEFAULT 0,
    `items` TEXT NOT NULL,
    `total` INT NOT NULL,
    `codes` VARCHAR(255) NOT NULL DEFAULT '',
    `damage` VARCHAR(100) NOT NULL DEFAULT '',
    `note` VARCHAR(255) NOT NULL DEFAULT '',
    `status` VARCHAR(20) NOT NULL DEFAULT 'pending',
    `revision` INT NOT NULL DEFAULT 0,
    `signature` LONGTEXT NULL,
    `invoice_id` INT NOT NULL DEFAULT 0,
    `mechanic` VARCHAR(100) NOT NULL DEFAULT '',
    `date` VARCHAR(20) NOT NULL,
    `created_at` BIGINT NOT NULL DEFAULT 0,
    `work` TEXT NULL,
    INDEX `job_status` (`job`, `status`),
    INDEX `plate` (`plate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_claims` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `estimate_id` INT NOT NULL,
    `job` VARCHAR(50) NOT NULL,
    `plate` VARCHAR(20) NOT NULL,
    `owner` VARCHAR(60) NOT NULL,
    `amount` INT NOT NULL,
    `deductible` INT NOT NULL,
    `payout` INT NOT NULL,
    `status` VARCHAR(20) NOT NULL DEFAULT 'pending',
    `reason` VARCHAR(30) NOT NULL DEFAULT '',
    `history` TEXT NULL,
    `filed_by` VARCHAR(100) NOT NULL DEFAULT '',
    `decided_by` VARCHAR(100) NOT NULL DEFAULT '',
    `date` VARCHAR(20) NOT NULL,
    `created_at` BIGINT NOT NULL DEFAULT 0,
    `decided_at` BIGINT NOT NULL DEFAULT 0,
    `paid_at` BIGINT NOT NULL DEFAULT 0,
    UNIQUE KEY `estimate` (`estimate_id`),
    INDEX `plate_time` (`plate`, `created_at`),
    INDEX `status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_insurance` (
    `identifier` VARCHAR(60) NOT NULL PRIMARY KEY,
    `expires_at` BIGINT NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- jobboard --------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_job_claims` (
    `kind` VARCHAR(10) NOT NULL,
    `ref` INT NOT NULL,
    `identifier` VARCHAR(80) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `job` VARCHAR(50) NOT NULL DEFAULT '',
    PRIMARY KEY (`kind`, `ref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_handover` (
    `kind` VARCHAR(10) NOT NULL,
    `ref` INT NOT NULL,
    `data` TEXT,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    PRIMARY KEY (`kind`, `ref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- maintenance -----------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_dtc` (
    `plate` VARCHAR(12) NOT NULL,
    `code` VARCHAR(10) NOT NULL,
    `first_seen` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`plate`, `code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- npccustomers ----------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_npc_orders` (
    `order_id` INT NOT NULL PRIMARY KEY
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- progression -----------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_progression` (
    `identifier` VARCHAR(60) NOT NULL PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `xp` INT NOT NULL DEFAULT 0,
    `level` INT NOT NULL DEFAULT 1,
    `certs` TEXT NULL,
    `daily` TEXT NULL,
    `updated` BIGINT NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_employee_stats` (
    `identifier` VARCHAR(60) NOT NULL,
    `job` VARCHAR(50) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `jobs` INT NOT NULL DEFAULT 0,
    `tasks` INT NOT NULL DEFAULT 0,
    `revenue` BIGINT NOT NULL DEFAULT 0,
    `commission` BIGINT NOT NULL DEFAULT 0,
    `xp` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`identifier`, `job`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_progress_log` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `identifier` VARCHAR(60) NOT NULL,
    `job` VARCHAR(50) NOT NULL DEFAULT '',
    `kind` VARCHAR(30) NOT NULL,
    `label` VARCHAR(100) NOT NULL DEFAULT '',
    `xp` INT NOT NULL DEFAULT 0,
    `revenue` INT NOT NULL DEFAULT 0,
    `date` VARCHAR(20) NOT NULL,
    INDEX `job_date` (`job`, `date`),
    INDEX `identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- reminders -------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_reminders` (
    `plate` VARCHAR(12) NOT NULL PRIMARY KEY,
    `sent_at` BIGINT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- tuning ----------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_vehicle_extras` (
    `plate` VARCHAR(12) NOT NULL PRIMARY KEY,
    `data` TEXT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- upgrades --------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_upgrades` (
    `job` VARCHAR(50) NOT NULL,
    `upgrade` VARCHAR(30) NOT NULL,
    `level` INT NOT NULL DEFAULT 0,
    `earned` BIGINT NOT NULL DEFAULT 0,
    PRIMARY KEY (`job`, `upgrade`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_upgrades_log` (
    `id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `job` VARCHAR(50) NOT NULL,
    `upgrade` VARCHAR(30) NOT NULL,
    `level` INT NOT NULL,
    `price` INT NOT NULL,
    `author` VARCHAR(100) NOT NULL,
    `date` VARCHAR(20) NOT NULL,
    KEY `job` (`job`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----- vehiclerecords --------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `p_mechanic_vehicle_records` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `plate` VARCHAR(12) NOT NULL,
    `kind` VARCHAR(20) NOT NULL,
    `label` VARCHAR(255) NOT NULL DEFAULT '',
    `note` VARCHAR(500) NOT NULL DEFAULT '',
    `data` TEXT NULL,
    `mileage` INT NOT NULL DEFAULT 0,
    `workshop` VARCHAR(100) NOT NULL DEFAULT '',
    `mechanic` VARCHAR(100) NOT NULL DEFAULT '',
    `created_at` INT NOT NULL DEFAULT 0,
    INDEX `plate_id` (`plate`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_vehicle_certs` (
    `plate` VARCHAR(12) NOT NULL PRIMARY KEY,
    `issued_at` INT NOT NULL DEFAULT 0,
    `expires_at` INT NOT NULL DEFAULT 0,
    `workshop` VARCHAR(100) NOT NULL DEFAULT '',
    `mechanic` VARCHAR(100) NOT NULL DEFAULT '',
    `inspection_id` INT NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_mechanic_vehicle_fines` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `plate` VARCHAR(12) NOT NULL,
    `owner` VARCHAR(60) NOT NULL DEFAULT '',
    `amount` INT NOT NULL DEFAULT 0,
    `violations` VARCHAR(500) NOT NULL DEFAULT '[]',
    `officer` VARCHAR(100) NOT NULL DEFAULT '',
    `status` VARCHAR(10) NOT NULL DEFAULT 'unpaid',
    `created_at` INT NOT NULL DEFAULT 0,
    INDEX `plate_status` (`plate`, `status`),
    INDEX `owner_status` (`owner`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================================================
-- UPGRADING AN OLDER DATABASE (only if your tables were created by an earlier
-- p_mechanic version and the resource could not add the new columns itself).
-- The tables above already contain these columns; CREATE TABLE IF NOT EXISTS does
-- not change existing tables, so run the lines for columns you are missing.
-- `ADD COLUMN IF NOT EXISTS` works on MariaDB; on MySQL remove `IF NOT EXISTS`
-- and run only the lines whose column is missing (it errors if it already exists).
-- =============================================================================

-- ALTER TABLE `p_mechanic_orders` ADD COLUMN IF NOT EXISTS `delivery` VARCHAR(20) NOT NULL DEFAULT 'delivery';
-- ALTER TABLE `p_mechanic_orders` ADD COLUMN IF NOT EXISTS `location` VARCHAR(50) NOT NULL DEFAULT '';
-- ALTER TABLE `p_mechanic_orders` ADD COLUMN IF NOT EXISTS `job` VARCHAR(50) NOT NULL DEFAULT '';
-- ALTER TABLE `p_mechanic_intakes` ADD COLUMN IF NOT EXISTS `mechanic_signature` LONGTEXT NULL;
-- ALTER TABLE `p_mechanic_intakes` ADD COLUMN IF NOT EXISTS `client_signature` LONGTEXT NULL;
-- ALTER TABLE `p_mechanic_invoices` ADD COLUMN IF NOT EXISTS `society_target` VARCHAR(50) NOT NULL DEFAULT '';
-- ALTER TABLE `p_mechanic_invoices` ADD COLUMN IF NOT EXISTS `customer_id` INT NOT NULL DEFAULT 0;
-- ALTER TABLE `p_mechanic_ecu` ADD COLUMN IF NOT EXISTS `flame_color` VARCHAR(16) NOT NULL DEFAULT '';
-- ALTER TABLE `p_mechanic_ecu` ADD COLUMN IF NOT EXISTS `map` LONGTEXT NULL;
-- ALTER TABLE `p_mechanic_ecu` ADD COLUMN IF NOT EXISTS `gain` FLOAT NULL;
-- ALTER TABLE `p_mechanic_ecu` ADD COLUMN IF NOT EXISTS `risk` INT NOT NULL DEFAULT 0;
-- ALTER TABLE `p_mechanic_maintenance` ADD COLUMN IF NOT EXISTS `ceramic` TINYINT(1) NOT NULL DEFAULT 0;
-- ALTER TABLE `p_mechanic_tuning_orders` ADD COLUMN IF NOT EXISTS `job` VARCHAR(50) NOT NULL DEFAULT '';
-- ALTER TABLE `p_mechanic_nitro` ADD COLUMN IF NOT EXISTS `shot` VARCHAR(8) NOT NULL DEFAULT '100';
-- ALTER TABLE `p_mechanic_maintenance` ADD COLUMN IF NOT EXISTS `last_trans` INT NOT NULL DEFAULT 0;
-- ALTER TABLE `p_mechanic_maintenance` ADD COLUMN IF NOT EXISTS `last_tyres` INT NOT NULL DEFAULT 0;
-- ALTER TABLE `p_mechanic_maintenance` ADD COLUMN IF NOT EXISTS `last_battery` INT NOT NULL DEFAULT 0;
-- ALTER TABLE `p_mechanic_maintenance` ADD COLUMN IF NOT EXISTS `last_coolant` INT NOT NULL DEFAULT 0;
-- ALTER TABLE `p_mechanic_invoices` ADD COLUMN IF NOT EXISTS `mechanic_signature` LONGTEXT NULL;
-- ALTER TABLE `p_mechanic_invoices` ADD COLUMN IF NOT EXISTS `client_signature` LONGTEXT NULL;
-- ALTER TABLE `p_mechanic_bookings` ADD COLUMN IF NOT EXISTS `location` VARCHAR(50) NOT NULL DEFAULT '';
-- ALTER TABLE `p_mechanic_estimates` ADD COLUMN IF NOT EXISTS `work` TEXT NULL;
-- ALTER TABLE `p_mechanic_claims` ADD COLUMN IF NOT EXISTS `paid_at` BIGINT NOT NULL DEFAULT 0;
-- ALTER TABLE `p_mechanic_invoices` ADD COLUMN IF NOT EXISTS `customer_identifier` VARCHAR(60) NOT NULL DEFAULT '';
-- ALTER TABLE `p_mechanic_invoices` ADD COLUMN IF NOT EXISTS `job` VARCHAR(50) NOT NULL DEFAULT '';
-- ALTER TABLE `p_mechanic_transactions` ADD COLUMN IF NOT EXISTS `job` VARCHAR(50) NOT NULL DEFAULT '';
-- ALTER TABLE `p_mechanic_workorders` ADD COLUMN IF NOT EXISTS `job` VARCHAR(50) NOT NULL DEFAULT '';
-- ALTER TABLE `p_mechanic_inspections` ADD COLUMN IF NOT EXISTS `job` VARCHAR(50) NOT NULL DEFAULT '';
-- ALTER TABLE `p_mechanic_intakes` ADD COLUMN IF NOT EXISTS `job` VARCHAR(50) NOT NULL DEFAULT '';
-- ALTER TABLE `p_mechanic_dyno` ADD COLUMN IF NOT EXISTS `job` VARCHAR(50) NOT NULL DEFAULT '';

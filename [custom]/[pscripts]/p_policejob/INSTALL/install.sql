-- These tables are normally created automatically when the resource starts
-- (via `MySQL.query CREATE TABLE IF NOT EXISTS` calls inside each module).
-- This file is provided so you can install them manually if you prefer.
--
-- Safe to re-run: every statement uses `CREATE TABLE IF NOT EXISTS`.

CREATE TABLE IF NOT EXISTS `p_policejob_outfits` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(64) NOT NULL,
    `job` VARCHAR(50) NOT NULL,
    `grades` JSON NOT NULL,
    `gender` VARCHAR(10) NOT NULL,
    `licenses` JSON DEFAULT NULL,
    `skin` LONGTEXT NOT NULL,
    `created_by` VARCHAR(100) NOT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    INDEX `idx_job_gender` (`job`, `gender`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- case files of the evidence system (people, evidence and log are JSON in `data`)
CREATE TABLE IF NOT EXISTS `p_policejob_cases` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `title` VARCHAR(120) NOT NULL,
    `status` VARCHAR(16) NOT NULL DEFAULT 'open',
    `created_by` VARCHAR(80) DEFAULT NULL,
    `created_at` INT NOT NULL DEFAULT 0,
    `data` LONGTEXT,
    PRIMARY KEY (`id`)
);

CREATE TABLE IF NOT EXISTS `p_policejob_bands` (
    `identifier` VARCHAR(60) NOT NULL,
    `name` VARCHAR(50) NOT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_policejob_k9` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `identifier` VARCHAR(60) NOT NULL,
    `playerId` INT,
    `breed` VARCHAR(50),
    `name` VARCHAR(50),
    `health` INT DEFAULT 200,
    `armor` INT DEFAULT 50,
    `active` TINYINT(1) DEFAULT 0,
    `spawned_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY `active_k9` (`identifier`, `active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_policejob_cctv` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(50) NOT NULL,
    `model` VARCHAR(50) NOT NULL,
    `coords` LONGTEXT NOT NULL,
    `rotation` LONGTEXT NOT NULL,
    `jobs` LONGTEXT NOT NULL,
    `broken` TINYINT(1) DEFAULT 0,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_policejob_prison_sentences` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `identifier` VARCHAR(60) NOT NULL,
    `player_name` VARCHAR(100) NOT NULL,
    `officer_name` VARCHAR(100) DEFAULT NULL,
    `officer_id` INT DEFAULT NULL,
    `reason` TEXT,
    `sentence_time` INT NOT NULL DEFAULT 0,
    `remaining_time` INT NOT NULL DEFAULT 0,
    `cell_id` INT DEFAULT NULL,
    `is_community_service` TINYINT(1) DEFAULT 0,
    `is_solitary` TINYINT(1) DEFAULT 0,
    `solitary_until` INT DEFAULT 0,
    `status` ENUM('active','released','escaped') DEFAULT 'active',
    `release_pending` TINYINT(1) NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `released_at` TIMESTAMP NULL DEFAULT NULL,
    INDEX `idx_identifier` (`identifier`),
    INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_policejob_prison_jobs` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `job_id` VARCHAR(50) NOT NULL,
    `label` VARCHAR(100) NOT NULL,
    `description` TEXT,
    `payment` INT DEFAULT 0,
    `duration` INT DEFAULT 30,
    `time_reduction` INT DEFAULT 0,
    `locations` LONGTEXT,
    `animation_dict` VARCHAR(100),
    `animation_clip` VARCHAR(100),
    `created_by` VARCHAR(60),
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `p_policejob_speedcams` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `cam_name` VARCHAR(100) NOT NULL UNIQUE,
    `model_name` VARCHAR(100) NOT NULL,
    `coords_x` FLOAT NOT NULL,
    `coords_y` FLOAT NOT NULL,
    `coords_z` FLOAT NOT NULL,
    `heading` FLOAT NOT NULL,
    `speed_limit` INT NOT NULL,
    `cam_distance` INT NOT NULL,
    `fine` INT NOT NULL,
    `fine_multiplier` TINYINT(1) NOT NULL DEFAULT 0,
    `blip_enabled` TINYINT(1) NOT NULL DEFAULT 1,
    `screen_effect` TINYINT(1) NOT NULL DEFAULT 1,
    `light_effect` TINYINT(1) NOT NULL DEFAULT 1,
    `sensors` LONGTEXT NOT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `police_mugshots` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `url` LONGTEXT NOT NULL,
    `suspect` VARCHAR(100) NOT NULL,
    `dob` VARCHAR(20) DEFAULT NULL,
    `officer` VARCHAR(100) NOT NULL,
    `description` TEXT,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/duty (Config.Duty): one row per shift, times in unix seconds
CREATE TABLE IF NOT EXISTS `p_policejob_duty` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `officer` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `job` VARCHAR(50) NOT NULL,
    `started_at` BIGINT NOT NULL,
    `ended_at` BIGINT NOT NULL,
    `active` TINYINT(1) NOT NULL DEFAULT 0,
    `paid` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    INDEX `idx_officer` (`officer`, `started_at`),
    INDEX `idx_job` (`job`, `ended_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- boss menu Certifications app (modules/bossmenu, Config.Certs): certificates held per officer
CREATE TABLE IF NOT EXISTS `p_policejob_certs` (
    `officer` VARCHAR(64) NOT NULL,
    `cert` VARCHAR(32) NOT NULL,
    `job` VARCHAR(50) NOT NULL DEFAULT '',
    `granted_by` VARCHAR(100) NOT NULL DEFAULT '',
    `granted_at` BIGINT NOT NULL,
    `expires_at` BIGINT NULL DEFAULT NULL,
    PRIMARY KEY (`officer`, `cert`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/batteringram/server.lua
CREATE TABLE IF NOT EXISTS `p_policejob_breach_log` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `door` VARCHAR(80) DEFAULT NULL,
    `coords` VARCHAR(60) DEFAULT NULL,
    `officer` VARCHAR(80) DEFAULT NULL,
    `officer_name` VARCHAR(100) DEFAULT NULL,
    `case_id` INT DEFAULT NULL,
    `warrant` VARCHAR(80) DEFAULT NULL,
    `at` INT NOT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/bodycam/server_clips.lua
CREATE TABLE IF NOT EXISTS `p_policejob_bodycam_clips` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `incident` VARCHAR(16) NOT NULL,
    `officer` VARCHAR(80) DEFAULT NULL,
    `officer_id` VARCHAR(80) DEFAULT NULL,
    `job` VARCHAR(50) DEFAULT NULL,
    `location` VARCHAR(120) DEFAULT NULL,
    `coords` VARCHAR(80) DEFAULT NULL,
    `subject` VARCHAR(80) DEFAULT NULL,
    `subject_id` VARCHAR(80) DEFAULT NULL,
    `frames` TEXT,
    `duration` INT NOT NULL DEFAULT 0,
    `case_id` INT DEFAULT NULL,
    `note` VARCHAR(255) DEFAULT NULL,
    `created_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `case_id` (`case_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/bolo/server.lua
CREATE TABLE IF NOT EXISTS `p_policejob_bolos` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `kind` VARCHAR(10) NOT NULL,
    `name` VARCHAR(100) DEFAULT NULL,
    `plate` VARCHAR(12) DEFAULT NULL,
    `model` VARCHAR(60) DEFAULT NULL,
    `colour` VARCHAR(40) DEFAULT NULL,
    `reason` VARCHAR(255) NOT NULL,
    `danger` VARCHAR(10) NOT NULL DEFAULT 'low',
    `photo` VARCHAR(1024) DEFAULT NULL,
    `last_seen` VARCHAR(100) DEFAULT NULL,
    `case_id` INT DEFAULT NULL,
    `officer` VARCHAR(100) NOT NULL,
    `created_at` INT NOT NULL,
    `expires_at` INT DEFAULT NULL,
    `officer_id` VARCHAR(80) DEFAULT NULL,
    `warned` TINYINT(1) NOT NULL DEFAULT 0,
    `seen_at` INT DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/bossmenu/server_audit.lua
CREATE TABLE IF NOT EXISTS `p_policejob_boss_log` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `job` VARCHAR(50) NOT NULL,
    `actor` VARCHAR(100),
    `action` VARCHAR(20) NOT NULL,
    `target` VARCHAR(150),
    `detail` VARCHAR(255),
    `at` INT NOT NULL,
    KEY `job_at` (`job`, `at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/bossmenu/server_audit.lua
CREATE TABLE IF NOT EXISTS `p_policejob_society_ledger` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `job` VARCHAR(50) NOT NULL,
    `category` VARCHAR(30) NOT NULL,
    `amount` INT NOT NULL,
    `at` INT NOT NULL,
    KEY `job_at` (`job`, `at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/bossmenu/server_audit.lua
CREATE TABLE IF NOT EXISTS `p_policejob_payroll` (
    `job` VARCHAR(50) NOT NULL,
    `grade` INT NOT NULL,
    `amount` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`job`, `grade`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/cctv/facial/server.lua
CREATE TABLE IF NOT EXISTS `p_policejob_cctv_snapshots` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `camera_id` INT NOT NULL,
    `camera_name` VARCHAR(50) NOT NULL,
    `officer` VARCHAR(100) NOT NULL,
    `image` LONGTEXT DEFAULT NULL,
    `subjects` LONGTEXT NOT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/cctv/facial/server.lua
CREATE TABLE IF NOT EXISTS `p_policejob_cctv_watchlist` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `suspect` VARCHAR(100) NOT NULL,
    `dob` VARCHAR(20) DEFAULT NULL,
    `mugshot` LONGTEXT DEFAULT NULL,
    `reason` VARCHAR(255) DEFAULT NULL,
    `officer` VARCHAR(100) NOT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/creator/server.lua
CREATE TABLE IF NOT EXISTS `p_policejob_maps` (
    `kind` VARCHAR(20) NOT NULL,
    `name` VARCHAR(80) NOT NULL,
    `content` MEDIUMTEXT NOT NULL,
    `officer` VARCHAR(100) DEFAULT NULL,
    `revision` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`kind`, `name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/departments/server_armoury.lua
CREATE TABLE IF NOT EXISTS `p_policejob_armoury_signout` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `armoury` VARCHAR(80) NOT NULL,
    `identifier` VARCHAR(80) NOT NULL,
    `name` VARCHAR(100),
    `item` VARCHAR(60) NOT NULL,
    `serial` VARCHAR(40),
    `out_at` INT NOT NULL,
    `returned_at` INT DEFAULT NULL,
    KEY `serial` (`serial`),
    KEY `armoury` (`armoury`, `out_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/evidences/server_forensics.lua
CREATE TABLE IF NOT EXISTS `p_policejob_evidence` (
    `uid` VARCHAR(24) NOT NULL,
    `type` VARCHAR(32) NOT NULL,
    `truth` LONGTEXT,
    `quality` INT NOT NULL DEFAULT 100,
    `status` VARCHAR(16) NOT NULL DEFAULT 'collected',
    `ready_at` INT DEFAULT NULL,
    `requested_by` VARCHAR(80) DEFAULT NULL,
    `results` LONGTEXT,
    `rev` INT NOT NULL DEFAULT 0,
    `ballistic` VARCHAR(20) DEFAULT NULL,
    `resolved` LONGTEXT,
    `custody` LONGTEXT,
    `holder` VARCHAR(80) DEFAULT NULL,
    `holder_name` VARCHAR(120) DEFAULT NULL,
    `created_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`uid`),
    KEY `ballistic` (`ballistic`),
    KEY `status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/evidences/server_forensics.lua
CREATE TABLE IF NOT EXISTS `p_policejob_forensic_records` (
    `identifier` VARCHAR(80) NOT NULL,
    `name` VARCHAR(120) DEFAULT NULL,
    `fingerprint` VARCHAR(40) DEFAULT NULL,
    `dna` VARCHAR(40) DEFAULT NULL,
    `source` VARCHAR(16) DEFAULT NULL,
    `updated_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`identifier`),
    KEY `fingerprint` (`fingerprint`),
    KEY `dna` (`dna`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/evidences/server_forensics.lua
CREATE TABLE IF NOT EXISTS `p_policejob_weapon_registry` (
    `serial` VARCHAR(40) NOT NULL,
    `ballistic` VARCHAR(20) DEFAULT NULL,
    `weapon` VARCHAR(60) DEFAULT NULL,
    `owner` VARCHAR(80) DEFAULT NULL,
    `owner_name` VARCHAR(120) DEFAULT NULL,
    `registered_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`serial`),
    KEY `ballistic` (`ballistic`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/evidences/server_forensics.lua
CREATE TABLE IF NOT EXISTS `p_policejob_ballistic_refs` (
    `ballistic` VARCHAR(20) NOT NULL,
    `serial` VARCHAR(40) DEFAULT NULL,
    `weapon` VARCHAR(60) DEFAULT NULL,
    `tested_by` VARCHAR(120) DEFAULT NULL,
    `tested_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`ballistic`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/frontdesk/server.lua
CREATE TABLE IF NOT EXISTS `p_policejob_frontdesk` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `kind` VARCHAR(10) NOT NULL,
    `owner` VARCHAR(60) NOT NULL,
    `name` VARCHAR(100) NOT NULL,
    `category` VARCHAR(40) NOT NULL,
    `location` VARCHAR(100) DEFAULT NULL,
    `details` TEXT DEFAULT NULL,
    `contact` TINYINT(1) NOT NULL DEFAULT 0,
    `status` VARCHAR(16) NOT NULL,
    `officer` VARCHAR(100) DEFAULT NULL,
    `price` INT NOT NULL DEFAULT 0,
    `issued` TINYINT(1) NOT NULL DEFAULT 0,
    `created_at` INT NOT NULL,
    `updated_at` INT NOT NULL,
    INDEX `owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/impound/server.lua
CREATE TABLE IF NOT EXISTS `police_impound` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `plate` VARCHAR(20) NOT NULL UNIQUE,
    `owner` VARCHAR(50) NOT NULL,
    `vehicle` LONGTEXT NOT NULL,
    `location` VARCHAR(50) NOT NULL,
    `reason` TEXT NOT NULL,
    `notes` LONGTEXT NULL,
    `photo` TEXT NULL,
    `price` INT NOT NULL DEFAULT 0,
    `duration` INT NOT NULL,
    `hold_until` INT NULL DEFAULT NULL,
    `officer_name` VARCHAR(100) NOT NULL,
    `officer_id` VARCHAR(50) NOT NULL,
    `impounded_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/interrogation/server.lua
CREATE TABLE IF NOT EXISTS `p_policejob_statements` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `case_id` INT NOT NULL,
    `room` VARCHAR(80) DEFAULT NULL,
    `suspect` VARCHAR(80) DEFAULT NULL,
    `suspect_id` VARCHAR(80) DEFAULT NULL,
    `officers` TEXT,
    `rights` TINYINT(1) NOT NULL DEFAULT 0,
    `rights_at` INT DEFAULT NULL,
    `lawyer` TINYINT(1) NOT NULL DEFAULT 0,
    `transcript` LONGTEXT,
    `duration` INT NOT NULL DEFAULT 0,
    `created_by` VARCHAR(80) DEFAULT NULL,
    `created_at` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `case_id` (`case_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/locker/server.lua
CREATE TABLE IF NOT EXISTS `p_policejob_locker_access` (
    `owner` VARCHAR(80) NOT NULL,
    `owner_name` VARCHAR(100),
    `grantee` VARCHAR(80) NOT NULL,
    `grantee_name` VARCHAR(100),
    PRIMARY KEY (`owner`, `grantee`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/tickets/server.lua
CREATE TABLE IF NOT EXISTS `police_tickets` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `ticket_number` VARCHAR(20) NOT NULL,
    `citizen_name` VARCHAR(100) NOT NULL,
    `citizen_id` VARCHAR(50) NOT NULL,
    `vehicle_plate` VARCHAR(20) DEFAULT '',
    `vehicle_model` VARCHAR(50) DEFAULT '',
    `violations` LONGTEXT NOT NULL,
    `total_fine` INT NOT NULL DEFAULT 0,
    `total_points` INT NOT NULL DEFAULT 0,
    `location` VARCHAR(200) DEFAULT '',
    `notes` TEXT DEFAULT NULL,
    `status` VARCHAR(20) NOT NULL DEFAULT 'pending',
    `issued_by` VARCHAR(100) NOT NULL,
    `officer_id` VARCHAR(50) NOT NULL,
    `issued_job` VARCHAR(50) NOT NULL DEFAULT '',
    `signed` TINYINT(1) NOT NULL DEFAULT 0,
    `signature` LONGTEXT DEFAULT NULL,
    `points_applied` TINYINT(1) NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `paid_at` TIMESTAMP NULL DEFAULT NULL,
    `escalated` TINYINT(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/tickets/server.lua
CREATE TABLE IF NOT EXISTS `police_license_points` (
    `citizen_id` VARCHAR(50) PRIMARY KEY,
    `points` INT NOT NULL DEFAULT 0,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- modules/trash/server.lua
CREATE TABLE IF NOT EXISTS `p_policejob_trash_log` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `trash` VARCHAR(64) NOT NULL,
    `who` VARCHAR(100),
    `items` TEXT,
    `at` INT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

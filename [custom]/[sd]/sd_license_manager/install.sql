-- Optional: the app creates this table itself on first use if it doesn't exist yet, so running
-- this manually isn't required. It's here so you can create it up front / review the schema.
CREATE TABLE IF NOT EXISTS `sd_license_manager_logs` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `citizenid` VARCHAR(50) NOT NULL,
    `type` VARCHAR(30) NOT NULL,
    `action` VARCHAR(10) NOT NULL,
    `actor` VARCHAR(100) NOT NULL,
    `created_at` BIGINT NOT NULL,
    PRIMARY KEY (`id`),
    KEY `citizenid` (`citizenid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

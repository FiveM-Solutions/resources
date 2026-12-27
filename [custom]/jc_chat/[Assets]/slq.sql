CREATE TABLE IF NOT EXISTS `jotadev_chat_commands` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(32) NOT NULL,
    `label` VARCHAR(40) DEFAULT NULL,
    `help` VARCHAR(90) DEFAULT NULL,
    `params` LONGTEXT DEFAULT NULL,
    `color` VARCHAR(7) NOT NULL DEFAULT '#6fabc5',
    `template_id` VARCHAR(48) NOT NULL DEFAULT 'default',
    `header_display` TINYINT(1) NOT NULL DEFAULT 0,
    `admin_only` TINYINT(1) NOT NULL DEFAULT 0,
    `allow_html` TINYINT(1) NOT NULL DEFAULT 0,
    `block_profanity` TINYINT(1) NOT NULL DEFAULT 1,
    `broadcast_all` TINYINT(1) NOT NULL DEFAULT 0,
    `private_message` TINYINT(1) NOT NULL DEFAULT 0,
    `anonymous` TINYINT(1) NOT NULL DEFAULT 0,
    `jobs` LONGTEXT DEFAULT NULL,
    `proximity_radius` DECIMAL(6,2) NOT NULL DEFAULT 0,
    `bubble_3d` TINYINT(1) NOT NULL DEFAULT 0,
    `bubble_3d_duration` INT UNSIGNED NOT NULL DEFAULT 8000,
    `bubble_3d_height` DECIMAL(4,2) NOT NULL DEFAULT 1.08,
    `created_by` VARCHAR(100) DEFAULT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO `jotadev_chat_commands`
    (`name`, `label`, `help`, `params`, `color`, `template_id`, `header_display`, `admin_only`, `allow_html`, `block_profanity`, `broadcast_all`, `private_message`, `anonymous`, `jobs`, `proximity_radius`, `created_by`)
VALUES
    ('ooc',      NULL,                   NULL,                   '[]',       '#8fd692', 'default',  0, 0, 0, 1, 0, 0, 0, NULL,            0,  'jc_chat'),
    ('me',       NULL,                    NULL,                 '[]',       '#d68f8f', 'me',       0, 0, 0, 1, 0, 0, 0, NULL,            15, 'jc_chat'),
    ('do',       NULL,                    NULL,            '[]',       '#d1d68f', 'do',       0, 0, 0, 1, 0, 0, 0, NULL,            15, 'jc_chat'),
    ('ayuda',    NULL,                 NULL,                  '[]',       '#d6ba8f', 'ayuda',    0, 0, 0, 1, 0, 0, 0, NULL,            0,  'jc_chat'),
    ('pid',      NULL,                    NULL,                       '[]',       '#a88fd6', 'id',       0, 0, 0, 1, 0, 0, 0, NULL,            0,  'jc_chat'),
    ('twt',      NULL,                 NULL,                   '[]',       '#8fc7d6', 'twt',      0, 0, 0, 1, 0, 0, 0, NULL,            0,  'jc_chat'),
    ('anontwt',  NULL,         NULL,         '[]',       '#8d3440', 'anontwt',  0, 0, 0, 1, 0, 0, 1, NULL,            0,  'jc_chat'),
    ('rpol',     NULL, NULL,        '[]',       '#8faed6', 'rpol',     0, 0, 0, 1, 0, 0, 0, '["police"]',    0,  'jc_chat'),
    ('mechanic', NULL,              NULL,        '[]',       '#d3a62a', 'mechanic', 0, 0, 0, 1, 0, 0, 0, '["mechanic"]',  0,  'jc_chat'),
    ('police',   NULL,        NULL,          '[]',       '#4d6cd1', 'police',   0, 0, 0, 1, 1, 0, 0, '["police"]',    0,  'jc_chat'),
    ('ems',      NULL,           NULL,             '[]',       '#e97d7d', 'ems',      0, 0, 0, 1, 1, 0, 0, '["ambulance"]', 0,  'jc_chat'),
    ('dados',    NULL,                    NULL,                           '[]',                '#e8d68f', 'default',  0, 0, 0, 1, 0, 0, 0, NULL,            20, 'jc_chat'),
    ('msg',      NULL,                   NULL,                           '[]',  '#8fd69e', 'msg',      1, 0, 0, 1, 0, 1, 0, NULL,            0,  'jc_chat'),
    ('example',  NULL,               NULL, '[]',       '#9b8fd6', 'example',  0, 0, 0, 1, 0, 0, 0, NULL,            0,  'jc_chat');

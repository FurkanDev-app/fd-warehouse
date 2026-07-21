CREATE TABLE IF NOT EXISTS `fdwh_storage_units` (
    `id`             INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `owner`          VARCHAR(64) NULL DEFAULT NULL,
    `economy_mode`   ENUM('rent','owned','auction') NOT NULL DEFAULT 'rent',
    `status`         ENUM('offline','online','for_sale','auction') NOT NULL DEFAULT 'for_sale',
    `price`          INT UNSIGNED NOT NULL DEFAULT 0,
    `rent_expire`    DATETIME NULL DEFAULT NULL,
    `weight_tier`    TINYINT UNSIGNED NOT NULL DEFAULT 1,
    `password`       CHAR(4) NOT NULL DEFAULT '0000',
    `coords_x`       FLOAT NOT NULL,
    `coords_y`       FLOAT NOT NULL,
    `coords_z`       FLOAT NOT NULL,
    `heading`        FLOAT NOT NULL DEFAULT 0.0,
    `street_label`   VARCHAR(128) NOT NULL DEFAULT '',
    `created_at`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_owner` (`owner`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `fdwh_upgrade_log` (
    `id`         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `unit_id`    INT UNSIGNED NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `from_tier`  TINYINT UNSIGNED NOT NULL,
    `to_tier`    TINYINT UNSIGNED NOT NULL,
    `cost`       INT UNSIGNED NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_unit` (`unit_id`),
    CONSTRAINT `fk_fdwh_upgrade_unit` FOREIGN KEY (`unit_id`) REFERENCES `fdwh_storage_units` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `fdwh_rent_log` (
    `id`         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `unit_id`    INT UNSIGNED NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `action`     ENUM('rent','renew','expire','purchase','auction_assign','release') NOT NULL,
    `amount`     INT UNSIGNED NOT NULL DEFAULT 0,
    `expire_at`  DATETIME NULL DEFAULT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_unit` (`unit_id`),
    CONSTRAINT `fk_fdwh_rent_unit` FOREIGN KEY (`unit_id`) REFERENCES `fdwh_storage_units` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `fdwh_password_log` (
    `id`           INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `unit_id`      INT UNSIGNED NOT NULL,
    `identifier`   VARCHAR(64) NOT NULL,
    `old_password` CHAR(4) NOT NULL,
    `new_password` CHAR(4) NOT NULL,
    `changed_by`   ENUM('owner','admin') NOT NULL DEFAULT 'owner',
    `created_at`   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_unit` (`unit_id`),
    CONSTRAINT `fk_fdwh_password_unit` FOREIGN KEY (`unit_id`) REFERENCES `fdwh_storage_units` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Outpost Roleplay (ORP) MariaDB / MySQL schema for use with SteelHullStudio/day8-mysql.
-- Import once into your MariaDB database: mysql -u <user> -p <db> < sql/orp.sql

CREATE TABLE IF NOT EXISTS orp_characters (
    id              VARCHAR(40)  NOT NULL PRIMARY KEY,
    steam_id        VARCHAR(32)  NOT NULL,
    slot            TINYINT      NOT NULL DEFAULT 1,
    name            VARCHAR(80)  NOT NULL,
    dob             VARCHAR(20)  DEFAULT NULL,
    cash            BIGINT       NOT NULL DEFAULT 500,
    bank            BIGINT       NOT NULL DEFAULT 2500,
    black           BIGINT       NOT NULL DEFAULT 0,
    job             VARCHAR(40)  NOT NULL DEFAULT 'unemployed',
    job_grade       INT          NOT NULL DEFAULT 0,
    licenses        JSON         DEFAULT NULL,
    look            JSON         DEFAULT NULL,
    last_pos        JSON         DEFAULT NULL,
    playtime_sec    INT          NOT NULL DEFAULT 0,
    updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_orp_char_steam (steam_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS orp_societies (
    job             VARCHAR(40)  NOT NULL PRIMARY KEY,
    balance         BIGINT       NOT NULL DEFAULT 0,
    updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS orp_stashes (
    id              VARCHAR(80)  NOT NULL PRIMARY KEY,
    label           VARCHAR(120) NOT NULL,
    data            LONGTEXT     NOT NULL,
    updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS orp_vehicles (
    id              INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
    owner_id        VARCHAR(40)  NOT NULL,
    plate           VARCHAR(16)  NOT NULL UNIQUE,
    model           VARCHAR(80)  NOT NULL,
    garage          VARCHAR(64)  DEFAULT 'central',
    stored          TINYINT(1)   NOT NULL DEFAULT 1,
    fuel            FLOAT        NOT NULL DEFAULT 100,
    health          FLOAT        NOT NULL DEFAULT 1000,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_orp_veh_owner (owner_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

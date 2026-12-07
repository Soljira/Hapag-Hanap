-- Hapag-Hanap database schema (MariaDB 10.4+ / MySQL 8)
-- Reconstructed from the queries used by the PHP code.
-- Docker loads this file automatically on first start (schema.sql, then seed.sql).
-- Without Docker:  mysql -u root -p < database/schema.sql && mysql -u root -p hapaghanap < database/seed.sql

CREATE DATABASE IF NOT EXISTS hapaghanap CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hapaghanap;

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS users (
    id          INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    email       VARCHAR(255) NOT NULL UNIQUE,
    password    VARCHAR(255) NOT NULL,                 -- bcrypt hash
    username    VARCHAR(100) NOT NULL,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    profile_pic VARCHAR(255) NULL,
    description TEXT         NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS recipes (
    id          INT UNSIGNED NOT NULL PRIMARY KEY,
    name        VARCHAR(150) NOT NULL,
    tagalog     VARCHAR(150) NULL,
    description TEXT         NULL,
    link        VARCHAR(500) NULL,                     -- original recipe on the author's site
    author      VARCHAR(150) NULL,
    image_path  VARCHAR(255) NULL,
    video_url   VARCHAR(255) NULL,
    UNIQUE KEY uq_recipes_name (name)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS recipe_details (
    recipe_id   INT UNSIGNED NOT NULL PRIMARY KEY,
    description TEXT NULL,
    prep_time   INT NULL,                              -- minutes
    cook_time   INT NULL,                              -- minutes
    total_time  INT NULL,                              -- minutes
    servings    INT NULL,
    calories    INT NULL,                              -- kcal
    FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ingredients (
    id         INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(100) NOT NULL UNIQUE,           -- slug, e.g. "soy-sauce"
    image_path VARCHAR(255) NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS recipe_ingredients (
    id            INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    recipe_id     INT UNSIGNED NOT NULL,
    ingredient_id INT UNSIGNED NULL,
    name          VARCHAR(150) NOT NULL,               -- display name, e.g. "Flour Stick Noodles"
    amount        VARCHAR(100) NULL,                   -- e.g. "250 grams"
    tagalog       VARCHAR(150) NULL,
    type          VARCHAR(150) NULL,                   -- e.g. "Thinly Sliced"
    KEY idx_ri_recipe (recipe_id),
    KEY idx_ri_ingredient (ingredient_id),
    FOREIGN KEY (recipe_id)     REFERENCES recipes(id)     ON DELETE CASCADE,
    FOREIGN KEY (ingredient_id) REFERENCES ingredients(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS recipe_instructions (
    id          INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    recipe_id   INT UNSIGNED NOT NULL,
    step_number INT NOT NULL,
    instruction TEXT NOT NULL,
    KEY idx_rinst_recipe (recipe_id, step_number),
    FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS recipe_nutrition (
    id        INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    recipe_id INT UNSIGNED NOT NULL,
    name      VARCHAR(100) NOT NULL,
    amount    VARCHAR(50)  NULL,
    KEY idx_rn_recipe (recipe_id),
    FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS recipe_information (
    id        INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    recipe_id INT UNSIGNED NOT NULL,
    title     VARCHAR(255) NOT NULL,
    content   TEXT NULL,
    KEY idx_rinfo_recipe (recipe_id),
    FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Dish types shown as tags and used by the tag filter on the recipe list
CREATE TABLE IF NOT EXISTS recipe_tags (
    recipe_id INT UNSIGNED NOT NULL,
    tag       VARCHAR(100) NOT NULL,
    PRIMARY KEY (recipe_id, tag),
    KEY idx_rt_tag (tag),
    FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Occasion tags, e.g. "Celebration"
CREATE TABLE IF NOT EXISTS recipe_special_tags (
    recipe_id INT UNSIGNED NOT NULL,
    tag       VARCHAR(100) NOT NULL,
    PRIMARY KEY (recipe_id, tag),
    FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS food_categories (
    id         INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(100) NOT NULL UNIQUE,
    image_path VARCHAR(255) NULL,
    color      VARCHAR(20)  NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS recipe_categories (
    recipe_id   INT UNSIGNED NOT NULL,
    category_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (recipe_id, category_id),
    FOREIGN KEY (recipe_id)   REFERENCES recipes(id)         ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES food_categories(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS user_favorites (
    user_id    INT UNSIGNED NOT NULL,
    recipe_id  INT UNSIGNED NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, recipe_id),
    FOREIGN KEY (user_id)   REFERENCES users(id)   ON DELETE CASCADE,
    FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Module 1 · Exercice StreamFlix · Script corrigé de GloDi (version validée du 13 décembre 2026)
-- À ranger dans : exercises/module-01-streamflix/streamflix.sql
-- Exécution :
--   createdb -U postgres streamflix
--   psql -U postgres -d streamflix -f exercises/module-01-streamflix/streamflix.sql

DROP TABLE IF EXISTS watching_history, devices, content_genres, genres, contents,
                     subscriptions, plan_prices, plans, users CASCADE;

-- 1. Utilisateurs
CREATE TABLE users (
    id_user bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_name text NOT NULL,
    user_country CHAR(2) NOT NULL CHECK (user_country ~ '^[A-Z]{2}$'),
    user_email text NOT NULL UNIQUE
);

-- 2. Plans d'abonnement
CREATE TABLE plans (
    id_plan bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    plan_type text NOT NULL UNIQUE
);

-- 3. Historique des prix des plans
CREATE TABLE plan_prices (
    id_price bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_plan bigint NOT NULL REFERENCES plans(id_plan),
    monthly_price numeric(9,2) NOT NULL CHECK (monthly_price >= 0),
    valid_from date NOT NULL,
    valid_to date,
    CHECK (valid_to IS NULL OR valid_to >= valid_from)
);

-- 4. Historique des abonnements utilisateurs
CREATE TABLE subscriptions (
    id_subscriptions bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_user bigint NOT NULL REFERENCES users(id_user),
    id_plan bigint NOT NULL REFERENCES plans(id_plan),
    start_date date NOT NULL,
    end_date date,
    CHECK (end_date IS NULL OR end_date >= start_date)
);

-- 5. Contenus
CREATE TABLE contents (
    id_content bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    content_title text NOT NULL,
    release_year smallint NOT NULL CHECK (release_year BETWEEN 1880 AND EXTRACT(YEAR FROM CURRENT_DATE))
);

-- 6. Genres
CREATE TABLE genres (
    id_genre bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    genre_name text NOT NULL UNIQUE
);

-- 7. Table de liaison contenus - genres
CREATE TABLE content_genres (
    id_content bigint NOT NULL REFERENCES contents(id_content) ON DELETE CASCADE,
    id_genre bigint NOT NULL REFERENCES genres(id_genre) ON DELETE CASCADE,
    PRIMARY KEY (id_content, id_genre)
);

-- 8. Appareils
CREATE TABLE devices (
    id_device bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    device_name text NOT NULL UNIQUE
);

-- 9. Historique de visionnage (Grain = 1 événement de lecture)
CREATE TABLE watching_history (
    id_watch bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_user bigint NOT NULL REFERENCES users(id_user),
    id_content bigint NOT NULL REFERENCES contents(id_content),
    id_device bigint NOT NULL REFERENCES devices(id_device),
    watched_at timestamptz NOT NULL,
    minutes_watched integer NOT NULL CHECK (minutes_watched >= 0)
);

-- ==========================================
-- DML : INSERTION DES DONNÉES
-- ==========================================

INSERT INTO plans (plan_type) VALUES
    ('Basic'),    -- id_plan = 1
    ('Standard'), -- id_plan = 2
    ('Premium');  -- id_plan = 3

INSERT INTO plan_prices (id_plan, monthly_price, valid_from, valid_to) VALUES
    (1, 7.99,  '2025-01-01', NULL),
    (2, 13.49, '2025-01-01', '2025-10-03'),
    (2, 13.99, '2025-10-04', NULL),
    (3, 17.99, '2025-01-01', NULL);

INSERT INTO users (user_name, user_country, user_email) VALUES
    ('lea',  'FR', 'lea@gmail.com'),  -- id_user = 1
    ('omar', 'MA', 'omar@gmail.com'), -- id_user = 2
    ('jin',  'KR', 'jin@gmail.com'),  -- id_user = 3
    ('sara', 'US', 'sara@gmail.com'); -- id_user = 4

INSERT INTO subscriptions (id_user, id_plan, start_date, end_date) VALUES
    (1, 3, '2025-09-01', NULL),
    (2, 2, '2025-09-01', NULL),
    (3, 1, '2025-09-15', NULL),
    (4, 3, '2025-09-20', NULL);

INSERT INTO contents (content_title, release_year) VALUES
    ('Dark Harbor', 2023), -- id_content = 1
    ('Chef Wars',   2024), -- id_content = 2
    ('Orbit kids',  2022); -- id_content = 3

INSERT INTO genres (genre_name) VALUES
    ('Thriller'),  -- id_genre = 1
    ('Drama'),     -- id_genre = 2
    ('Reality'),   -- id_genre = 3
    ('Animation'), -- id_genre = 4
    ('Family');    -- id_genre = 5

INSERT INTO content_genres (id_content, id_genre) VALUES
    (1, 1), -- Dark Harbor -> Thriller
    (1, 2), -- Dark Harbor -> Drama
    (2, 3), -- Chef Wars   -> Reality
    (3, 4), -- Orbit kids  -> Animation
    (3, 5); -- Orbit kids  -> Family

INSERT INTO devices (device_name) VALUES
    ('TV'),     -- id_device = 1
    ('Mobile'), -- id_device = 2
    ('Laptop'), -- id_device = 3
    ('Tablet'); -- id_device = 4

INSERT INTO watching_history (id_user, id_content, id_device, watched_at, minutes_watched) VALUES
    (1, 1, 1, '2025-10-01 21:04:00+02', 52), -- Ligne 1 : Léa sur TV
    (1, 1, 1, '2025-10-02 20:47:00+02', 49), -- Ligne 2 : Léa sur TV
    (2, 2, 2, '2025-10-02 13:15:00+01', 38), -- Ligne 3 : Omar sur Mobile
    (1, 2, 3, '2025-10-03 22:30:00+02', 41), -- Ligne 4 : Léa sur Laptop
    (3, 1, 2, '2025-10-03 23:59:00+09', 12), -- Ligne 5 : Jin sur Mobile
    (2, 3, 4, '2025-10-04 10:00:00+01', 25), -- Ligne 6 : Omar sur Tablet
    (3, 3, 1, '2025-10-04 18:20:00+09', 0),  -- Ligne 7 : Jin sur TV
    (4, 1, 1, '2025-10-05 19:00:00-04', 55); -- Ligne 8 : Sara sur TV

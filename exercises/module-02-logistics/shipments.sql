-- Module 2 · Exercice FAANG « Amazon Logistics : livraisons en retard »
-- Crée la table de l'exercice dans une base séparée :
--   psql -U postgres -c "CREATE DATABASE logistics;"
--   psql -U postgres -d logistics -f shipments.sql

-- Toutes les conversions timestamptz -> date se feront à l'heure de Paris.
-- (Sans cette ligne, le résultat de delivered_at::date dépendrait du fuseau de ta session.)
SET TIME ZONE 'Europe/Paris';

DROP TABLE IF EXISTS shipments;

CREATE TABLE shipments (
    shipment_id    integer      PRIMARY KEY,
    order_ref      text         NOT NULL UNIQUE,
    carrier        text         NOT NULL,
    country_code   char(2)      NOT NULL,
    weight_kg      numeric(6,2) CHECK (weight_kg > 0),        -- NULL = poids non renseigné
    promised_date  date         NOT NULL,                     -- date de livraison promise au client
    shipped_at     timestamptz,                               -- NULL = pas encore expédié
    delivered_at   timestamptz,                               -- NULL = pas encore livré
    return_reason  text                                       -- NULL = aucun retour
);

INSERT INTO shipments VALUES
  (1,  'A-1001', 'DHL',       'FR',  1.20, '2025-11-03', '2025-11-01 09:00+01', '2025-11-02 14:00+01', NULL),
  (2,  'A-1002', 'UPS',       'DE',  3.50, '2025-11-04', '2025-11-02 10:30+01', '2025-11-06 11:00+01', NULL),
  (3,  'A-1003', 'DHL',       'FR',  0.80, '2025-11-05', '2025-11-03 08:15+01', '2025-11-05 18:20+01', 'damaged'),
  (4,  'A-1004', 'Colissimo', 'FR', 12.00, '2025-11-06', '2025-11-04 16:00+01', NULL,                  NULL),
  (5,  'A-1005', 'UPS',       'BE',  NULL, '2025-11-07', NULL,                  NULL,                  NULL),
  (6,  'A-1006', 'DHL',       'US',  2.10, '2025-11-10', '2025-11-05 12:00-05', '2025-11-12 09:00-05', 'wrong_size'),
  (7,  'A-1007', 'FedEx',     'US', 25.40, '2025-11-12', '2025-11-08 07:45-05', '2025-11-11 15:30-05', NULL),
  (8,  'A-1008', 'Colissimo', 'FR',  0.50, '2025-11-14', '2025-11-12 11:00+01', '2025-11-14 23:30+01', NULL),
  (9,  'A-1009', 'FedEx',     'CA', 25.40, '2025-11-18', '2025-11-14 10:00-05', NULL,                  NULL),
  (10, 'A-1010', 'DHL',       'DE',  4.75, '2025-11-20', NULL,                  NULL,                  NULL),
  (11, 'A-1011', 'UPS',       'FR', 25.40, '2025-11-09', '2025-11-06 09:00+01', '2025-11-13 10:00+01', 'damaged'),
  (12, 'A-1012', 'Colissimo', 'BE',  1.00, '2025-11-08', '2025-11-07 15:00+01', '2025-11-08 09:30+01', NULL);

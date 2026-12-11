-- NovaMarket · Module 1 · Données de départ
-- À exécuter APRÈS ton 01_schema.sql :  psql -d novamarket -f sql/02_seed.sql
-- Si ton schéma respecte la spécification, ce script passe sans aucune erreur.

BEGIN;

INSERT INTO customers (customer_id, email, full_name, country_code, signup_at, is_premium) VALUES
  (1, 'amina.diallo@example.com',  'Amina Diallo',   'FR', '2025-01-12 09:15:00+01', true),
  (2, 'lucas.martin@example.com',  'Lucas Martin',   'FR', '2025-02-03 18:40:00+01', false),
  (3, 'sofia.rossi@example.com',   'Sofia Rossi',    'IT', '2025-02-20 12:05:00+01', false),
  (4, 'kevin.mbala@example.com',   'Kevin Mbala',    'BE', '2025-03-08 21:30:00+01', true),
  (5, 'emma.schmidt@example.com',  'Emma Schmidt',   'DE', '2025-04-15 07:55:00+02', false),
  (6, 'yanis.benali@example.com',  'Yanis Benali',   'FR', '2025-05-01 14:20:00+02', false),
  (7, 'grace.nkosi@example.com',   'Grace Nkosi',    'CA', '2025-06-22 16:45:00-04', true),
  (8, 'hugo.lefevre@example.com',  'Hugo Lefèvre',   'FR', '2025-09-30 10:10:00+02', false);

INSERT INTO products (product_id, sku, product_name, category, unit_price, is_active) VALUES
  (1, 'ELEC-001', 'Casque Bluetooth Nova',     'Électronique', 89.90,  true),
  (2, 'ELEC-002', 'Chargeur rapide 65W',       'Électronique', 34.99,  true),
  (3, 'HOME-001', 'Lampe de bureau LED',       'Maison',       42.50,  true),
  (4, 'HOME-002', 'Cafetière italienne',       'Maison',       29.00,  false),
  (5, 'BOOK-001', 'SQL pour l''analyse',       'Livres',       39.00,  true),
  (6, 'SPRT-001', 'Tapis de yoga',             'Sport',        24.90,  true);

INSERT INTO orders (order_id, customer_id, ordered_at, status) VALUES
  (1,  1, '2025-03-01 10:00:00+01', 'delivered'),
  (2,  2, '2025-03-05 19:30:00+01', 'delivered'),
  (3,  1, '2025-04-11 08:45:00+02', 'delivered'),
  (4,  3, '2025-04-18 13:10:00+02', 'cancelled'),
  (5,  4, '2025-05-02 22:05:00+02', 'shipped'),
  (6,  5, '2025-06-09 09:00:00+02', 'paid'),
  (7,  7, '2025-07-14 17:25:00-04', 'delivered'),
  (8,  1, '2025-08-20 11:11:00+02', 'pending'),
  (9,  6, '2025-10-02 20:00:00+02', 'delivered'),
  (10, 4, '2025-10-15 07:30:00+02', 'paid');

-- unit_price est le prix AU MOMENT de la commande (il peut différer du prix catalogue actuel).
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
  (1, 1, 1, 89.90), (1, 2, 2, 34.99),
  (2, 5, 1, 39.00),
  (3, 3, 1, 42.50), (3, 6, 2, 24.90),
  (4, 4, 1, 29.00),
  (5, 1, 1, 79.90),
  (6, 2, 1, 34.99), (6, 5, 3, 39.00),
  (7, 6, 1, 24.90),
  (8, 3, 2, 42.50),
  (9, 1, 1, 89.90), (9, 5, 1, 35.00),
  (10, 2, 4, 34.99);

-- Les id ont été forcés : on recale les séquences IDENTITY pour les prochains INSERT.
SELECT setval(pg_get_serial_sequence('customers', 'customer_id'), (SELECT max(customer_id) FROM customers));
SELECT setval(pg_get_serial_sequence('products',  'product_id'),  (SELECT max(product_id)  FROM products));
SELECT setval(pg_get_serial_sequence('orders',    'order_id'),    (SELECT max(order_id)    FROM orders));

COMMIT;

-- NovaMarket · Module 1 · Tests de contraintes
-- Chaque instruction ci-dessous DOIT échouer si ton schéma est correct.
-- Exécute :  psql -d novamarket -f sql/04_tests_contraintes.sql
-- (sans ON_ERROR_STOP, pour voir les 8 erreurs une par une)
-- Résultat attendu : 8 lignes ERROR, 0 ligne "INSERT 0 1" ou "UPDATE 1".

-- T1 · email en double
INSERT INTO customers (email, full_name, country_code) VALUES ('amina.diallo@example.com', 'Copie', 'FR');

-- T2 · code pays invalide (3 lettres)
INSERT INTO customers (email, full_name, country_code) VALUES ('test2@example.com', 'Test Deux', 'FRA');

-- T3 · nom manquant
INSERT INTO customers (email, full_name, country_code) VALUES ('test3@example.com', NULL, 'FR');

-- T4 · prix négatif
INSERT INTO products (sku, product_name, category, unit_price) VALUES ('TEST-004', 'Produit test', 'Test', -5);

-- T5 · statut hors liste
UPDATE orders SET status = 'lost' WHERE order_id = 1;

-- T6 · commande pour un client qui n'existe pas
INSERT INTO orders (customer_id, status) VALUES (999, 'pending');

-- T7 · quantité nulle
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES (2, 1, 0, 89.90);

-- T8 · même produit deux fois dans la même commande
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES (1, 1, 1, 89.90);

-- NovaMarket · Module 1 · Premiers KPI (aperçu)
-- Ces requêtes te sont données : SELECT sera étudié en détail au Module 2.
-- Ton travail : les exécuter, noter les résultats dans le README et les interpréter en une phrase chacun.

-- KPI 1 · Nombre total de clients
SELECT count(*) AS nb_clients FROM customers;

-- KPI 2 · Part des clients premium (%)
SELECT round(100.0 * count(*) FILTER (WHERE is_premium) / count(*), 1) AS pct_premium
FROM customers;

-- KPI 3 · Chiffre d'affaires brut des commandes non annulées
SELECT sum(oi.quantity * oi.unit_price) AS ca_brut
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
WHERE o.status <> 'cancelled';

-- KPI 4 · Nombre de commandes par statut
SELECT status, count(*) AS nb_commandes
FROM orders
GROUP BY status
ORDER BY nb_commandes DESC;

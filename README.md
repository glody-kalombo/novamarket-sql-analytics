# NovaMarket Analytics : Modélisation et KPI E-commerce

Ce projet propose une architecture de base de données relationnelle et analytique sous PostgreSQL pour centraliser les données transactionnelles de Novamarket

---

## 1. Contexte NovaMarket

**NovaMarket** est une plateforme e-commerce en pleine croissance qui cherche à structurer son suivi analytique. L'equipe a pour mission de mesurer :
* La dynamique d'acquisition et la répartition géographique des clients.
* L'évolution du chiffre d'affaires réel et le panier moyen par commande validée.
* La performance du catalogue produits et la qualité de l'exécution des commandes.

---

## 2. Modèle de données


```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : passe
    ORDERS ||--|{ ORDER_ITEMS : contient
    PRODUCTS ||--o{ ORDER_ITEMS : figure_dans
    CUSTOMERS {
        bigint customer_id PK
        text email UK
    }

    customers {
        bigint customer_id PK
        text email UK
        text full_name
        char(2) country_code "ISO 3166 (^[A-Z]{2}\$)"
        timestamptz signup_at "DEFAULT NOW()"
        boolean is_premium "DEFAULT FALSE"
    }

    products {
        bigint product_id PK
        text sku UK
        text product_name
        text category
        numeric(10_2) unit_price "CHECK (> 0)"
        boolean is_active "DEFAULT TRUE"
    }

    orders {
        bigint order_id PK
        bigint customer_id FK
        timestamptz ordered_at "DEFAULT NOW()"
        text status "pending, paid, shipped, delivered, cancelled"
    }

    order_items {
        bigint order_id PK, FK "ON DELETE CASCADE"
        bigint product_id PK, FK
        integer quantity "CHECK (> 0)"
        numeric(9_2) unit_price "CHECK (>= 0)"
    }
```

### Grain de chaque table
* **`customers`**: Une ligne représente un client unique.
* **`products`**: Une ligne représente un produit du catalogue.
* **`orders`**: Une ligne représente une commande.
* **`order_items`**: Une ligne représente un produit dans une commande.

## 3. Choix de conception

1. **Historisation du prix unitaire (`order_items.unit_price`)** : Bien que `products.unit_price` existe, le prix est dupliqué dans `order_items` au moment de l'achat pour figer le montant historique de la transaction et éviter qu'une future hausse de tarif n'altère le chiffre d'affaires passé.
2. **Clé primaire composite sur `order_items` (`order_id, product_id`)** : Garantit structurellement l'unicité d'un produit par commande : Si un client achète 2 fois le même article. c'est la colonne `quantity` qui est incrémentée plutôt que créer un doublon.
3. **Horodatage avec fuseau horaire (`timestamptz`)** : Les dates (`signup_at` et `ordered_at`) utilisent `timestamptz` afin de normaliser les transactions en UTC et d'éviter les decalages horaires liés aux clients internationaux.
4. **Suppression en cascade (`ON DELETE CASCADE`) sur  `order_items`** : Si une commande est supprimée, de la table parente `orders`, ses lignes de details associées sont automatiquement nettoyées pour éviter toute donnée isolée.

---

## 4. Qualité des données

Pour garantir la fiabilité des analyses en aval, plusieurs règles d'intégrité sont appliquées directement au niveau du schéma.

* **Validation des code des pays (`CHECK (country_code ~ '^[A-Z]{2}$')`)** : Empêche la saisie de pays sous des formats hétérogènes et impose la norme ISO 3166 à 2 lettres majuscules.
* **Contrôle de statuts de commande (`CHECK (status IN ('pending', 'paid', 'shipped', 'delivered', 'cancelled'))`)** : Bloque l'insertion d'états non reconnus qui fausseraient les calculs.
* **Quantités strictement positifs (`CHECK (quantity > 0)` et et prix qui est nulle ou positif `CHECK (unit_price >= 0)`)** : Empêche l'enregistrement de commandes fantômes à quantité nulle ou des montants négatifs erronés.
* **Intégrité référentielle (`FOREIGN KEY`)** : Interdit la création d'une commande pour un client inexistant ou l'ajout d'un produit inconnu dans le panier.

---

## 5. KPI (Indicateurs clés de Performance)

Les résultats ce-dessous sont extraits de l'exécution du script [`03_kpi.sql`]

| KPI | Valeur | Interprétation |
|---|---|---|
| **Nombre total de clients (`nb_clients`)** | **8** | Représente la taille actuelle de la base utilisateurs enregistrés sur la plateforme. |
| **Part de clients Premium (`pct_premium`)** | **37,5 %** | Indique que plus d'un tiers des clients ont souscrit à l'offre payante, démontrant une forte adhésion au programme de fidélité, soit 3 clients sur 8|
| **Chiffre d'affaires brut (`ca_brut`)** | **897,83 €** | Reflète le volume financier total généré par l'ensemble des lignes de commandes enregistrées. |
| **Commandes par statut (`nb_commandes`)** | **5 `delivered`**, 2 `paid`, 1 `shipped`, 1 `pending`, 1 `cancelled` | Montre que 80 % des commandes (8 sur 10) sont validées ou en cours d'acheminement, avec un faible taux d'annulation (10 %). |

---

## 6. Comment exécuter le projet

Depuis un terminal (Git Bash ou Linux/macOS) avec PostgreSQL installé, exécute les scripts dans l'ordre suivant pour initialiser la base, charge les données et lancer les analyses :

```bash
# 1. Créer la base de données
createdb -U postgres novamarket

# 2. Créer les tables et les contraintes (DDL)
psql -U postgres -d novamarket -f sql/01_schema.sql

# 3. Insérer le jeu de données initial (DML)
psql -U postgres -d novamarket -f sql/02_seed.sql

# 4. Calculer les indicateurs business (KPI)
psql -U postgres -d novamarket -f sql/03_kpi.sql

# 5. Exécuter la suite de tests de qualité des données
psql -U postgres -d novamarket -f sql/04_tests_contraintes.sql
```

---

## 7. Feuille de route 

Prochaines évolutions analytiques prévues pour enrichir le dépôt : 
* [ ] **Analyse de cohortes & Rétention**
* [ ] **Window Functions avancées**
* [ ] **Segmentation RFM**
* [ ] **Automatisation Python**

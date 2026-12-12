# Modèle de données Novamarket

```mermaid
erDiagram
    customers ||--o{ orders : passe
    orders ||--|{ order_items : contient
    products ||--o{ order_items : figure_dans
    customers {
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

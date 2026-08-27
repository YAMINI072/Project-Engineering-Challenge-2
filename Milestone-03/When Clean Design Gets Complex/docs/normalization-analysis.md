# Database Normalization Analysis

## Problems in the original schema

The original `products` table violates **First Normal Form (1NF)** because `categories` and `product_tags` store multiple values in comma-separated strings. It also mixes product, supplier, and inventory entities in one table, which creates duplication whenever a supplier provides multiple products or a product is stocked in multiple warehouses.

The supplier columns create update anomalies: changing a supplier phone number requires updating every product row for that supplier. The inventory columns also assume one warehouse per product and cannot represent multiple product-warehouse stock records without adding repeated columns. These design choices make the table difficult to maintain and extend.

## 3NF redesign

The normalized schema separates each entity into its own table:

| Entity or relationship | Table | Purpose |
|---|---|---|
| Supplier | `suppliers` | Stores supplier attributes once. |
| Product | `products` | Stores product attributes and a supplier foreign key. |
| Category | `categories` | Stores each category name once. |
| Product-category relationship | `product_categories` | Resolves the many-to-many product/category relationship. |
| Product tags | `product_tags` | Stores one tag per row rather than a multi-valued column. |
| Warehouse | `warehouses` | Stores each warehouse location once. |
| Inventory | `inventory` | Resolves product stock by warehouse. |

Every non-key attribute depends on the key, the whole key, and nothing but the key. Primary keys enforce row identity, foreign keys enforce relationships, and unique constraints prevent duplicate supplier emails, categories, and warehouse locations.

## Query and performance trade-offs

The revised queries use joins to retrieve related information, so they are more verbose than queries against the original denormalized table. The benefit is consistent updates, flexible relationships, and the ability to support multiple categories, tags, and warehouses without changing the schema. Indexes on foreign keys and frequently filtered columns improve join and lookup performance. The partial low-stock index is useful for the common `stock_quantity < 10` filter, while the additional indexes add storage and write-maintenance cost.

## Verification

The schema can be applied to a PostgreSQL database, after which the queries in `queries/product_queries.sql` can be run. Query 2 accepts `:category_name` and Query 5 accepts `:tag` as application parameters. Query 1 aggregates stock across warehouses, Query 3 retrieves supplier details through a foreign-key join, and Query 4 reports low-stock records with their warehouse locations.

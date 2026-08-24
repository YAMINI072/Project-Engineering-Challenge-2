-- PRODUCT QUERIES FOR THE NORMALIZED 3NF SCHEMA

-- Query 1: Get all products with their supplier and inventory summary.
SELECT
    p.product_id,
    p.product_name,
    p.price,
    s.supplier_name,
    COALESCE(SUM(i.stock_quantity), 0) AS total_stock_quantity
FROM products AS p
JOIN suppliers AS s ON s.supplier_id = p.supplier_id
LEFT JOIN inventory AS i ON i.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.price, s.supplier_name
ORDER BY p.product_id;

-- Query 2: Find products assigned to a specific category.
-- Parameterize :category_name in application code.
SELECT DISTINCT
    p.product_id,
    p.product_name,
    p.price
FROM products AS p
JOIN product_categories AS pc ON pc.product_id = p.product_id
JOIN categories AS c ON c.category_id = pc.category_id
WHERE c.category_name = :category_name
ORDER BY p.product_name;

-- Query 3: Find supplier details for every product.
SELECT
    p.product_id,
    p.product_name,
    s.supplier_name,
    s.supplier_phone,
    s.supplier_email
FROM products AS p
JOIN suppliers AS s ON s.supplier_id = p.supplier_id
ORDER BY p.product_id;

-- Query 4: Find product/warehouse records with low stock.
SELECT
    p.product_name,
    w.warehouse_location,
    i.stock_quantity
FROM inventory AS i
JOIN products AS p ON p.product_id = i.product_id
JOIN warehouses AS w ON w.warehouse_id = i.warehouse_id
WHERE i.stock_quantity < 10
ORDER BY i.stock_quantity, p.product_name;

-- Query 5: Find products by tag without parsing a comma-separated column.
-- Parameterize :tag in application code.
SELECT DISTINCT
    p.product_id,
    p.product_name,
    p.price
FROM products AS p
JOIN product_tags AS pt ON pt.product_id = p.product_id
WHERE pt.tag = :tag
ORDER BY p.product_name;
USE digikala;

-- 15 sql queries here!

-- ## Product Analytics

-- 1: show products from a specific category 
SELECT 
    p.product_id, 
    p.product_name, 
    MIN(sp.price) as starting_price
FROM Product p
JOIN Seller_Product sp ON p.product_id = sp.product_id
WHERE p.category_id = (SELECT category_id FROM Category WHERE category_name = 'mobile')
GROUP BY p.product_id, p.product_name;


-- 2: search with name 
SELECT * FROM Product WHERE product_name LIKE '%samsung%';


-- 3: filter products based on price range 
SELECT DISTINCT 
    p.product_id, 
    p.product_name, 
    p.product_code
FROM Product p
JOIN Seller_Product sp ON p.product_id = sp.product_id
WHERE sp.price BETWEEN 5000000 AND 20000000;


-- 4: filter the 2 recent added products 
SELECT * FROM Product ORDER BY product_id DESC LIMIT 2;


-- 5: Top 2 best-selling products (by quantity) 
SELECT 
    p.product_id,
    p.product_name,
    SUM(oi.quantity) as total_sold,
    SUM(oi.quantity * oi.unit_price) as total_revenue
FROM Order_Item oi
JOIN Orders o ON oi.order_id = o.order_id 
JOIN Seller_Product sp ON oi.listing_id = sp.listing_id 
JOIN Product p ON sp.product_id = p.product_id 
WHERE o.order_status IN ('DELIVERED', 'SHIPPED')
GROUP BY p.product_id, p.product_name
ORDER BY total_sold DESC
LIMIT 2;


-- 6: 2 top products with highest total discount value 
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    SUM(oi.discount_amount) as total_customer_savings, 
    SUM(oi.quantity) as total_units_sold,
    COUNT(DISTINCT o.order_id) as discounted_orders_count
FROM Product p
JOIN Category c ON p.category_id = c.category_id 
JOIN Seller_Product sp ON p.product_id = sp.product_id 
JOIN Order_Item oi ON sp.listing_id = oi.listing_id 
JOIN Orders o ON oi.order_id = o.order_id 
WHERE o.order_status IN ('DELIVERED', 'SHIPPED')
  AND p.is_active = TRUE
  AND oi.discount_amount > 0
GROUP BY p.product_id, p.product_name, c.category_name
ORDER BY total_customer_savings DESC
LIMIT 2;

-- 8: Price comparison for same product and variation across sellers 
SELECT 
    p.product_name,
    pv.variation_name,
    COUNT(DISTINCT s.store_name) as seller_count,
    MIN(sp.price) as lowest_price,
    MAX(sp.price) as highest_price,
    GROUP_CONCAT(DISTINCT s.store_name SEPARATOR ', ') as sellers
FROM Seller_Product sp
JOIN Product p ON sp.product_id = p.product_id
JOIN Seller s ON sp.seller_id = s.user_id
JOIN Product_Variation pv ON sp.variation_id = pv.variation_id
WHERE sp.status = 'ACTIVE'
GROUP BY p.product_id, pv.variation_id, p.product_name, pv.variation_name
HAVING COUNT(DISTINCT s.store_name) > 1 
ORDER BY seller_count DESC, p.product_name;


-- 9: Price comparison for same product/variation across sellers 
SELECT 
    p.product_name,
    pv.variation_name,
    s.store_name,
    sp.price,
    sp.stock_qty
FROM Seller_Product sp
JOIN Product p ON sp.product_id = p.product_id
JOIN Seller s ON sp.seller_id = s.user_id
JOIN Product_Variation pv ON sp.variation_id = pv.variation_id
WHERE sp.status = 'ACTIVE'
  AND EXISTS (
    SELECT 1 
    FROM Seller_Product sp2 
    WHERE sp2.product_id = sp.product_id 
      AND sp2.variation_id = sp.variation_id
      AND sp2.status = 'ACTIVE'
      AND sp2.seller_id != sp.seller_id 
  )
ORDER BY p.product_name, pv.variation_name, sp.price;


-- 10: Cheapest seller for a specific product (Samsung)
SELECT 
    p.product_name,
    pv.variation_name,
    s.store_name,
    sp.price,
    sp.stock_qty
FROM Seller_Product sp
JOIN Product p ON sp.product_id = p.product_id
JOIN Seller s ON sp.seller_id = s.user_id
JOIN Product_Variation pv ON sp.variation_id = pv.variation_id
WHERE sp.status = 'ACTIVE' 
  AND p.product_name = 'Samsung Galaxy S25 Ultra'
  AND sp.price = (
    SELECT MIN(sp2.price)
    FROM Seller_Product sp2
    WHERE sp2.product_id = sp.product_id 
      AND sp2.variation_id = sp.variation_id
      AND sp2.status = 'ACTIVE'
  )
ORDER BY p.product_name, pv.variation_name;


-- 11: Get total price for ALL orders
SELECT 
    order_id,
    order_number,
    order_status,
    FORMAT(shipping_cost, 0) as shipping_cost,
    FORMAT(tax_amount, 0) as tax_amount,
    FORMAT(total_amount, 0) as total_cart_price -- just read the stored value!
FROM Orders
ORDER BY order_id;

-- 12: history of orders of one specific customer (REFACTORED)
SELECT * FROM Orders 
WHERE customer_id = (
    SELECT u.user_id 
    FROM User u 
    JOIN Customer c ON u.user_id = c.user_id 
    WHERE u.username = 'customer1'
)
ORDER BY order_date DESC;


-- 13: list of items of an specific order
SELECT 
    p.product_name,
    oi.quantity,
    oi.unit_price as gross_unit_price,
    oi.discount_amount,
    ((oi.unit_price - oi.discount_amount) * oi.quantity) as net_item_total
FROM Order_Item oi
JOIN Seller_Product sp ON oi.listing_id = sp.listing_id
JOIN Product p ON sp.product_id = p.product_id
JOIN Orders o ON oi.order_id = o.order_id
WHERE o.order_number = 'ORD-1005';


-- 14: Top 2 customers by total spend
SELECT 
    c.user_id,
    CONCAT(u.first_name, ' ', u.last_name) as customer_name,
    COUNT(DISTINCT o.order_id) as order_count,
    FORMAT(SUM(o.total_amount), 0) as total_spent_formatted,
    FORMAT(AVG(o.total_amount), 0) as avg_order_value
FROM Orders o
JOIN Customer c ON o.customer_id = c.user_id
JOIN User u ON c.user_id = u.user_id
WHERE o.order_status IN ('DELIVERED', 'SHIPPED')
GROUP BY c.user_id
ORDER BY SUM(o.total_amount) DESC -- Sort by raw number
LIMIT 2;


-- 15: monthly sales report
SELECT 
    m.month,
    COUNT(o.order_id) AS order_count,
    SUM(o.total_amount) AS total_revenue,
    AVG(o.total_amount) AS avg_order_value,
    SUM(oi.quantity) AS total_items_sold
FROM (
    SELECT 
        order_id,
        DATE_FORMAT(order_date, '%Y-%m') AS month,
        total_amount
    FROM Orders
    WHERE order_status IN ('DELIVERED', 'SHIPPED')
) m
JOIN Orders o ON o.order_id = m.order_id
LEFT JOIN Order_Item oi ON oi.order_id = o.order_id
GROUP BY m.month
ORDER BY m.month DESC
LIMIT 12;

-- 16: Top performing sellers by revenue 
SELECT 
    s.user_id,
    s.store_name,
    s.satisfaction_rate,
    COUNT(DISTINCT o.order_id) as total_orders,
    SUM(oi.quantity) as items_sold,
    FORMAT(SUM(oi.quantity * (oi.unit_price - oi.discount_amount)), 0) as total_net_revenue
FROM Seller s
JOIN Seller_Product sp ON s.user_id = sp.seller_id
JOIN Order_Item oi ON sp.listing_id = oi.listing_id
JOIN Orders o ON oi.order_id = o.order_id
WHERE o.order_status IN ('DELIVERED', 'SHIPPED')
GROUP BY s.user_id, s.store_name, s.satisfaction_rate
ORDER BY SUM(oi.quantity * (oi.unit_price - oi.discount_amount)) DESC
LIMIT 2;
USE digikala;

-- 7 sql queries here
 
-- =============================================
-- PART 1:  users (USING NEW PROCEDURES)
-- =============================================

-- user 1: Seller only (using sp_register_seller)
CALL sp_register_seller(
    'seller1',                   -- p_username
    'seller1.shop@example.com',  -- p_email
    '09123456789',               -- p_phone
    'Ali',                       -- p_first_name
    'Akhavan',                   -- p_last_name
    '1985-05-15',                -- p_birth_date (added)
    '14000212-00001',            -- p_registration_number
    '2023-01-15',                -- p_registration_date
    'Ali Shop',                  -- p_store_name
    'Best electronics store',    -- p_store_description 
    'INDIVIDUAL',                -- p_seller_type
    0.85                         -- p_satisfaction_rate 
);

-- user 2: Seller only (different from your original)
CALL sp_register_seller(
    'seller2',
    'seller2.shop@example.com',
    '09123456790',
    'Ehsan',
    'Vandaki',
    '1990-08-20',
    '14000212-00011',
    '2023-02-01',
    'Ehsan Electronics',
    'Gaming and computer accessories',
    'INDIVIDUAL',
    0.92
);

-- user 3: Customer only
CALL sp_register_customer(
    'customer1',
    'customer1@example.com',
    '09129876543',
    'Mohammad',
    'Rezaei',
    '1995-03-10'  -- birth_date
);

-- user 4: Customer only
CALL sp_register_customer(
    'customer2',
    'customer2@example.com',
    '09129876544',
    'Sohrab',
    'Sepehri',
    '1988-11-25'
);

-- user 5: Another customer for more testing
CALL sp_register_customer(
    'customer3',
    'customer3@example.com',
    '09129876545',
    'Fatemeh',
    'Ahmadi',
    '1992-07-30'
);


-- get user IDs
SET @seller_user_id_1 = (SELECT user_id FROM Seller WHERE store_name = 'Ali Shop' LIMIT 1);
SET @seller_user_id_2 = (SELECT user_id FROM Seller WHERE store_name = 'Ehsan Electronics' LIMIT 1);

SET @customer_user_id_1 = (SELECT user_id FROM User WHERE username = 'customer1' LIMIT 1);
SET @customer_user_id_2 = (SELECT user_id FROM User WHERE username = 'customer2' LIMIT 1);
SET @customer_user_id_3 = (SELECT user_id FROM User WHERE username = 'customer3' LIMIT 1);

-- ===== Address =====
-- Address for Ali Shop (seller user 1)
INSERT INTO Address (
    user_id, address_name, phone_number, 
    postal_code, province, city, 
    exact_address, house_number, is_default
) VALUES (
    @seller_user_id_1, 
    'آدرس منزل',  -- Home Address
    '09123456789',
    '1234567890',
    'Tehran',
    'Tehran',
    'خیابان ولیعصر، بین میدان ولیعصر و طالقانی، کوچه بهار، پلاک ۱۲',
    '۱۲',
    TRUE
),
(
    @seller_user_id_1, 
    'آدرس فروشگاه',  -- Shop Address
    '09123456789',
    '1234567891',
    'Tehran',
    'Tehran',
    'خیابان جمهوری، بین حافظ و فردوسی، پاساژ نور، طبقه اول، واحد ۵',
    '۵',
    FALSE
);

-- Address for Ehsan Electronics (seller user 2)
INSERT INTO Address (
    user_id, address_name, phone_number, 
    postal_code, province, city, 
    exact_address, house_number, is_default
) VALUES (
    @seller_user_id_2, 
    'دفتر مرکزی',
    '09123456790',
    '1357902468',
    'Tehran',
    'Tehran',
    'خیابان کارگر شمالی، جنب دانشگاه تهران، پلاک ۵۰',
    '۵۰',
    TRUE
);

-- Address for Mohammad Rezaei (customer user 1)
INSERT INTO Address (
    user_id, address_name, phone_number, 
    postal_code, province, city, 
    exact_address, house_number, is_default
) VALUES (
    @customer_user_id_1, 
    'خانه',  -- Home
    '09129876543',
    '9876543210',
    'Isfahan',
    'Isfahan',
    'میدان آزادی، خیابان جی، کوچه سعادت آباد، ساختمان پردیس، طبقه سوم',
    '۳',
    TRUE
),
(
    @customer_user_id_1, 
    'خانه پدری',  -- Parents' House
    '09187654321',
    '9876543211',
    'Isfahan',
    'Isfahan',
    'میدان نقش جهان، خیابان حکیم نظامی، کوچه مسجد جامع، پلاک ۲۴',
    '۲۴',
    TRUE
);

-- -- Get address IDs for customer 1  
-- SET @customer1_home_address = (SELECT address_id FROM Address WHERE user_id = @customer_user_id_1 AND address_name = 'خانه');

-- -- Set it as default
-- CALL sp_set_default_address(@customer_user_id_1, @customer1_home_address);

-- Address for Sohrab Sepehri (customer user 2)
INSERT INTO Address (
    user_id, address_name, phone_number, 
    postal_code, province, city, 
    exact_address, house_number, is_default
) VALUES (
    @customer_user_id_2, 
    'آدرس اصلی',
    '09129876544',
    '1122334455',
    'Shiraz',
    'Shiraz',
    'خیابان زند، کوچه پارک، پلاک ۱۵',
    '۱۵',
    TRUE
);

-- Address for Fatemeh Ahmadi (customer user 3)
INSERT INTO Address (
    user_id, address_name, phone_number, 
    postal_code, province, city, 
    exact_address, house_number, is_default
) VALUES (
    @customer_user_id_3, 
    'منزل',
    '09129876545',
    '5566778899',
    'Mashhad',
    'Mashhad',
    'بلوار وکیل آباد، مجتمع تجاری الماس، طبقه چهارم',
    '۴',
    TRUE
);

-- CALL sp_set_default_address(@seller_user_id_1, [address_id]);
-- CALL sp_set_default_address(@customer_user_id_1, [address_id]);
-- etc.

-- =============================================
-- PART 2: products 
-- =============================================

--  CATEGORIES 
INSERT INTO Category (parent_category_id, category_name) VALUES
(NULL, 'root'),
(1, 'digital'),
(2, 'mobile'),
(2, 'laptop'),
(1, 'home'),
(5, 'sofa');

SET @root_cat_id   = (SELECT category_id FROM Category WHERE category_name = 'root');
SET @digital_cat_id= (SELECT category_id FROM Category WHERE category_name = 'digital');
SET @mobile_cat_id = (SELECT category_id FROM Category WHERE category_name = 'mobile');
SET @laptop_cat_id = (SELECT category_id FROM Category WHERE category_name = 'laptop');
SET @home_cat_id   = (SELECT category_id FROM Category WHERE category_name = 'home');
SET @sofa_cat_id   = (SELECT category_id FROM Category WHERE category_name = 'sofa');


--  ATTRIBUTES 
INSERT INTO Attribute (attribute_name, attribute_type, unit) VALUES
('brand', 'TEXT', NULL),
('model', 'TEXT', NULL),
('color', 'TEXT', NULL),
('storage_capacity', 'NUMBER', 'GB'),
('RAM', 'NUMBER', 'GB'),
('operating_system', 'TEXT', NULL),
('screen_size', 'NUMBER', 'inch'),
('cpu_model', 'TEXT', NULL),
('graphics_card', 'TEXT', NULL),
('ssd_capacity', 'NUMBER', 'GB'),
('material', 'TEXT', NULL),
('seating_capacity', 'NUMBER', 'persons'),
('assembly_required', 'BOOLEAN', NULL);

SET @brand_attr_id     = (SELECT attribute_id FROM Attribute WHERE attribute_name = 'brand');
SET @model_attr_id     = (SELECT attribute_id FROM Attribute WHERE attribute_name = 'model');
SET @color_attr_id     = (SELECT attribute_id FROM Attribute WHERE attribute_name = 'color');
SET @storage_attr_id   = (SELECT attribute_id FROM Attribute WHERE attribute_name = 'storage_capacity');
SET @ram_attr_id       = (SELECT attribute_id FROM Attribute WHERE attribute_name = 'RAM');
SET @os_attr_id        = (SELECT attribute_id FROM Attribute WHERE attribute_name = 'operating_system');
SET @screen_attr_id    = (SELECT attribute_id FROM Attribute WHERE attribute_name = 'screen_size');
SET @cpu_attr_id       = (SELECT attribute_id FROM Attribute WHERE attribute_name = 'cpu_model');
SET @gpu_attr_id       = (SELECT attribute_id FROM Attribute WHERE attribute_name = 'graphics_card');
SET @ssd_attr_id       = (SELECT attribute_id FROM Attribute WHERE attribute_name = 'ssd_capacity');
SET @material_attr_id  = (SELECT attribute_id FROM Attribute WHERE attribute_name = 'material');
SET @seating_attr_id   = (SELECT attribute_id FROM Attribute WHERE attribute_name = 'seating_capacity');
SET @assembly_attr_id  = (SELECT attribute_id FROM Attribute WHERE attribute_name = 'assembly_required');


--  PRODUCTS 
INSERT INTO Product (
  category_id, product_code, product_name,
  description, is_active
) VALUES
(@mobile_cat_id, 'DKP-17918956', 'Samsung Galaxy S25 Ultra',
 'Samsung Galaxy S25 Ultra Dual SIM, 256GB, 12GB RAM', TRUE),

(@mobile_cat_id, 'DKP-20125788', 'Apple iPhone 17 Pro Max',
 'Apple iPhone 17 Pro Max ZAA, 512GB', TRUE),

(@laptop_cat_id, 'DKP-20458679', 'Lenovo LOQ 15IRX10 Laptop',
 'Intel i7, 64GB RAM, 2TB SSD, RTX 5050', TRUE),

(@sofa_cat_id, 'DKP-18054455', 'Anzo Coco Plain Sofa',
 'Seven-Seater Fabric Sofa', TRUE);

SET @samsung_id = (SELECT product_id FROM Product WHERE product_code = 'DKP-17918956');
SET @apple_id   = (SELECT product_id FROM Product WHERE product_code = 'DKP-20125788');
SET @lenovo_id  = (SELECT product_id FROM Product WHERE product_code = 'DKP-20458679');
SET @sofa_id    = (SELECT product_id FROM Product WHERE product_code = 'DKP-18054455');


--  PRODUCT - ATTRIBUTE  
INSERT INTO Product_Attribute VALUES
(@samsung_id, @brand_attr_id, 'Samsung'),
(@samsung_id, @model_attr_id, 'Galaxy S25 Ultra'),
(@samsung_id, @color_attr_id, 'Black'),
(@samsung_id, @storage_attr_id, '256'),
(@samsung_id, @ram_attr_id, '12'),
(@samsung_id, @os_attr_id, 'Android'),
(@samsung_id, @screen_attr_id, '6.8'),

(@apple_id, @brand_attr_id, 'Apple'),
(@apple_id, @model_attr_id, 'iPhone 17 Pro Max'),
(@apple_id, @color_attr_id, 'Titanium Gray'),
(@apple_id, @storage_attr_id, '512'),
(@apple_id, @ram_attr_id, '12'),
(@apple_id, @os_attr_id, 'iOS'),
(@apple_id, @screen_attr_id, '6.9'),

(@lenovo_id, @brand_attr_id, 'Lenovo'),
(@lenovo_id, @model_attr_id, 'LOQ 15IRX10'),
(@lenovo_id, @ram_attr_id, '64'),
(@lenovo_id, @cpu_attr_id, 'Intel Core i7-14700HX'),
(@lenovo_id, @gpu_attr_id, 'RTX 5050'),
(@lenovo_id, @ssd_attr_id, '2048'),
(@lenovo_id, @screen_attr_id, '15.6'),

(@sofa_id, @brand_attr_id, 'Anzo'),
(@sofa_id, @color_attr_id, 'Beige'),
(@sofa_id, @material_attr_id, 'Fabric'),
(@sofa_id, @seating_attr_id, '7'),
(@sofa_id, @assembly_attr_id, 'TRUE');


--  VARIATIONS
-- Samsung variations 
INSERT INTO Product_Variation (product_id, variation_name, sku, additional_price, is_active) VALUES
(@samsung_id, 'Black, 12GB RAM', 'SM-S925UZK-BLACK-1', 0, TRUE),
(@samsung_id, 'Black, 16GB RAM', 'SM-S925UZK-BLACK-2', 5000000, TRUE),
(@samsung_id, 'White, 12GB RAM', 'SM-S925UZK-WHITE', 0, TRUE),
(@samsung_id, 'Blue, 12GB RAM', 'SM-S925UZK-BLUE', 0, TRUE);

-- Apple variations
INSERT INTO Product_Variation (product_id, variation_name, sku, additional_price, is_active) VALUES
(@apple_id, 'Titanium Gray, 512GB', 'MPXV3LL/A', 0, TRUE),
(@apple_id, 'Silver, 512GB', 'MPXV4LL/A', 0, TRUE);

-- Lenovo variation
INSERT INTO Product_Variation (product_id, variation_name, sku, additional_price, is_active) VALUES
(@lenovo_id, 'Intel i7, 64GB, 2TB, RTX 5050', '82XV00F9IR', 0, TRUE);

-- Sofa variations
INSERT INTO Product_Variation (product_id, variation_name, sku, additional_price, is_active) VALUES
(@sofa_id, 'Beige Fabric', 'ANZO-COCO-BEIGE', 0, TRUE),
(@sofa_id, 'Gray Fabric', 'ANZO-COCO-GRAY', 0, TRUE);

SET @samsung_var1 = (SELECT variation_id FROM Product_Variation WHERE sku = 'SM-S925UZK-BLACK-1');
SET @samsung_var2 = (SELECT variation_id FROM Product_Variation WHERE sku = 'SM-S925UZK-BLACK-2');
SET @samsung_var3 = (SELECT variation_id FROM Product_Variation WHERE sku = 'SM-S925UZK-WHITE');
SET @samsung_var4 = (SELECT variation_id FROM Product_Variation WHERE sku = 'SM-S925UZK-BLUE');
SET @apple_var1 = (SELECT variation_id FROM Product_Variation WHERE sku = 'MPXV3LL/A');
SET @apple_var2 = (SELECT variation_id FROM Product_Variation WHERE sku = 'MPXV4LL/A');
SET @lenovo_var = (SELECT variation_id FROM Product_Variation WHERE sku = '82XV00F9IR');
SET @sofa_var1 = (SELECT variation_id FROM Product_Variation WHERE sku = 'ANZO-COCO-BEIGE');
SET @sofa_var2 = (SELECT variation_id FROM Product_Variation WHERE sku = 'ANZO-COCO-GRAY');

-- SELLER LISTINGS 
INSERT INTO Seller_Product (seller_id, product_id, variation_id, seller_sku, price, stock_qty, status) VALUES
-- Samsung listings
(@seller_user_id_1, @samsung_id, @samsung_var1, 'SM-S925UZKAXAA-S1', 39990000, 15, 'ACTIVE'),  -- Changed SKU
(@seller_user_id_2, @samsung_id, @samsung_var1, 'SM-S925UZKAXAA-S2', 41000000, 15, 'ACTIVE'),  -- Changed SKU
(@seller_user_id_1, @samsung_id, @samsung_var2, 'SM-S925UZKAXAB', 39990000, 8, 'ACTIVE'),
(@seller_user_id_1, @samsung_id, @samsung_var3, 'SM-S925UZK-WHITE', 40990000, 8, 'ACTIVE'),  -- Fixed: should be WHITE

-- Apple listings
(@seller_user_id_1, @apple_id, @apple_var1, 'MPXV3LL/A', 65990000, 10, 'ACTIVE'),
(@seller_user_id_2, @apple_id, @apple_var2, 'MPXV4LL/A', 65990000, 12, 'ACTIVE'),

-- Lenovo listing
(@seller_user_id_1, @lenovo_id, @lenovo_var, '82XV00F9IR', 127500000, 4, 'ACTIVE'),

-- Sofa listings
(@seller_user_id_2, @sofa_id, @sofa_var1, 'ANZO-COCO-BEIGE', 18500000, 7, 'ACTIVE'),
(@seller_user_id_2, @sofa_id, @sofa_var2, 'ANZO-COCO-GRAY', 18500000, 5, 'ACTIVE');


-- Get listing IDs CORRECTLY
SET @samsung_listing1 = (SELECT listing_id FROM Seller_Product WHERE seller_sku = 'SM-S925UZKAXAA-S1' AND seller_id = @seller_user_id_1);
SET @samsung_listing1_2 = (SELECT listing_id FROM Seller_Product WHERE seller_sku = 'SM-S925UZKAXAA-S2' AND seller_id = @seller_user_id_2);
SET @samsung_listing2 = (SELECT listing_id FROM Seller_Product WHERE seller_sku = 'SM-S925UZKAXAB' AND seller_id = @seller_user_id_1);
SET @samsung_listing3 = (SELECT listing_id FROM Seller_Product WHERE seller_sku = 'SM-S925UZK-WHITE' AND seller_id = @seller_user_id_1);  -- Changed to WHITE
SET @apple_listing1 = (SELECT listing_id FROM Seller_Product WHERE seller_sku = 'MPXV3LL/A' AND seller_id = @seller_user_id_1);
SET @apple_listing2 = (SELECT listing_id FROM Seller_Product WHERE seller_sku = 'MPXV4LL/A' AND seller_id = @seller_user_id_2);
SET @lenovo_listing = (SELECT listing_id FROM Seller_Product WHERE seller_sku = '82XV00F9IR' AND seller_id = @seller_user_id_1);
SET @sofa_listing1 = (SELECT listing_id FROM Seller_Product WHERE seller_sku = 'ANZO-COCO-BEIGE' AND seller_id = @seller_user_id_2);
SET @sofa_listing2 = (SELECT listing_id FROM Seller_Product WHERE seller_sku = 'ANZO-COCO-GRAY' AND seller_id = @seller_user_id_2);

-- DEBUG: Check all listing IDs are set
SELECT 
    @samsung_listing1 as samsung1,
    @samsung_listing1_2 as samsung1_2,
    @samsung_listing2 as samsung2,
    @samsung_listing3 as samsung3,
    @apple_listing1 as apple1,
    @apple_listing2 as apple2,
    @lenovo_listing as lenovo,
    @sofa_listing1 as sofa1,
    @sofa_listing2 as sofa2;


-- ===== ORDERS =====
-- Create orders with initial status PENDING
INSERT INTO Orders (order_number, customer_id, order_status, shipping_cost, tax_amount, shipping_address_id, order_date) VALUES
('ORD-1001', @customer_user_id_1, 'PENDING', 500000, 3999000, 
 (SELECT address_id FROM Address WHERE user_id = @customer_user_id_1 AND address_name = 'خانه'),
 '2024-01-15 10:30:00'),

('ORD-1002', @customer_user_id_1, 'PENDING', 300000, 3299500, 
 (SELECT address_id FROM Address WHERE user_id = @customer_user_id_1 AND address_name = 'خانه'),
 '2024-01-20 14:45:00'),

('ORD-1003', @customer_user_id_1, 'PENDING', 0, 6375000, 
 (SELECT address_id FROM Address WHERE user_id = @customer_user_id_1 AND address_name = 'خانه'),
 '2024-02-01 09:15:00'),

('ORD-1004', @customer_user_id_1, 'PENDING', 0, 1850000, 
 (SELECT address_id FROM Address WHERE user_id = @customer_user_id_1 AND address_name = 'خانه'),
 '2024-02-05 16:20:00'),
 
-- Order with multiple products for customer 2
('ORD-1005', @customer_user_id_2, 'PENDING', 1000000, 12649000, 
 (SELECT address_id FROM Address WHERE user_id = @customer_user_id_2 AND address_name = 'آدرس اصلی'),
 '2024-02-10 11:20:00');

SET @order1_id = (SELECT order_id FROM Orders WHERE order_number = 'ORD-1001');
SET @order2_id = (SELECT order_id FROM Orders WHERE order_number = 'ORD-1002');
SET @order3_id = (SELECT order_id FROM Orders WHERE order_number = 'ORD-1003');
SET @order4_id = (SELECT order_id FROM Orders WHERE order_number = 'ORD-1004');
SET @order5_id = (SELECT order_id FROM Orders WHERE order_number = 'ORD-1005'); 

-- ===== ORDER ITEMS =====
-- Add items to the orders
INSERT INTO Order_Item (order_id, listing_id, quantity, unit_price, discount_amount) VALUES
-- Order 1: 2 Samsung Galaxy S25 Ultra (black variant)
(@order1_id, @samsung_listing1, 2, 39990000, 1500),

-- Order 2: 1 Apple iPhone 17 Pro Max (titanium gray variant)
(@order2_id, @apple_listing1, 1, 65990000, 2500),

-- Order 3: 1 Lenovo laptop
(@order3_id, @lenovo_listing, 1, 127500000, 1000),

-- Order 4: 2 Sofas (beige variant) - PENDING order
(@order4_id, @sofa_listing1, 2, 18500000, 0),

-- Order 5: MULTIPLE PRODUCTS (laptop + apple phone + sofa + samsung)
(@order5_id, @lenovo_listing, 1, 127500000, 5000),      -- Lenovo laptop
(@order5_id, @apple_listing2, 1, 65990000, 3000),       -- Apple Silver variant
(@order5_id, @sofa_listing2, 1, 18500000, 0),           -- Gray sofa
(@order5_id, @samsung_listing3, 1, 40990000, 2000);     -- Blue Samsung

-- ===== RECALCULATE ORDER TOTALS =====
-- Use your procedure to calculate correct totals
CALL sp_calculate_order_total(@order1_id);
CALL sp_calculate_order_total(@order2_id);
CALL sp_calculate_order_total(@order3_id);
CALL sp_calculate_order_total(@order4_id);
CALL sp_calculate_order_total(@order5_id);

-- ===== CREATE WALLET DEPOSITS FIRST =====
-- Get wallet IDs (already created by registration procedures)
SET @customer1_wallet_id = (SELECT wallet_id FROM Wallet WHERE user_id = @customer_user_id_1);
SET @customer2_wallet_id = (SELECT wallet_id FROM Wallet WHERE user_id = @customer_user_id_2);

-- Add initial deposits so customers have money to spend
INSERT INTO Transactions (
    transaction_type, amount, source_wallet_id, destination_wallet_id, 
    description, status, reference_id
) VALUES
-- Customer 1 deposit
('DEPOSIT', 300000000, NULL, @customer1_wallet_id, 'Initial deposit', 'COMPLETED', NULL),

-- Customer 2 deposit  
('DEPOSIT', 300000000, NULL, @customer2_wallet_id, 'Initial deposit', 'COMPLETED', NULL);

-- =============================================
-- DEMONSTRATION STEPS BELOW (Run separately to show triggers)
-- =============================================

-- STEP 1: Show inventory before orders
SELECT sp.listing_id, p.product_name, sp.stock_qty 
FROM Seller_Product sp
JOIN Product p ON sp.product_id = p.product_id
ORDER BY p.product_name;

-- STEP 2: Process Order 1 (PENDING → PROCESSING)
UPDATE Orders SET order_status = 'PROCESSING' WHERE order_id = @order1_id;

-- STEP 3: Process Order 2
UPDATE Orders SET order_status = 'PROCESSING' WHERE order_id = @order2_id;

-- STEP 4: Process Order 3
UPDATE Orders SET order_status = 'PROCESSING' WHERE order_id = @order3_id;

-- STEP 5: Process Order 5 (customer 2)
UPDATE Orders SET order_status = 'PROCESSING' WHERE order_id = @order5_id;

-- STEP 6: Show inventory after processing
SELECT sp.listing_id, p.product_name, sp.stock_qty 
FROM Seller_Product sp
JOIN Product p ON sp.product_id = p.product_id
ORDER BY p.product_name;

-- STEP 7: Make payments for processed orders
INSERT INTO Transactions (transaction_type, amount, source_wallet_id, destination_wallet_id, description, status, reference_id) VALUES
('PAYMENT', (SELECT total_amount FROM Orders WHERE order_id = @order1_id), @customer1_wallet_id, NULL, 'Payment for ORD-1001', 'COMPLETED', @order1_id),
('PAYMENT', (SELECT total_amount FROM Orders WHERE order_id = @order2_id), @customer1_wallet_id, NULL, 'Payment for ORD-1002', 'COMPLETED', @order2_id),
('PAYMENT', (SELECT total_amount FROM Orders WHERE order_id = @order3_id), @customer1_wallet_id, NULL, 'Payment for ORD-1003', 'COMPLETED', @order3_id),
('PAYMENT', (SELECT total_amount FROM Orders WHERE order_id = @order5_id), @customer2_wallet_id, NULL, 'Payment for ORD-1005', 'COMPLETED', @order5_id);

-- STEP 8: Show wallet balances
SELECT u.username, w.balance 
FROM Wallet w
JOIN User u ON w.user_id = u.user_id;

-- STEP 9: Ship orders (PROCESSING → SHIPPED)
UPDATE Orders SET order_status = 'SHIPPED' WHERE order_id = @order1_id;
UPDATE Orders SET order_status = 'SHIPPED' WHERE order_id = @order2_id;
UPDATE Orders SET order_status = 'SHIPPED' WHERE order_id = @order5_id;

-- STEP 10: Deliver orders (SHIPPED → DELIVERED) - Awards points!
UPDATE Orders SET order_status = 'DELIVERED' WHERE order_id = @order1_id;
UPDATE Orders SET order_status = 'DELIVERED' WHERE order_id = @order2_id;
UPDATE Orders SET order_status = 'DELIVERED' WHERE order_id = @order5_id;

-- STEP 11: Show DigiClub points earned
SELECT u.username, c.digiclub_score, 
       (SELECT COUNT(*) FROM Orders o WHERE o.customer_id = u.user_id AND o.order_status = 'DELIVERED') as delivered_orders
FROM Customer c
JOIN User u ON c.user_id = u.user_id;

-- STEP 12: Cancel an order (Order 4) - Restores inventory
-- First process it
UPDATE Orders SET order_status = 'PROCESSING' WHERE order_id = @order4_id;
-- Then cancel it
UPDATE Orders SET order_status = 'CANCELLED' WHERE order_id = @order4_id;

-- STEP 13: Final inventory status
SELECT sp.listing_id, p.product_name, sp.stock_qty, sp.status
FROM Seller_Product sp
JOIN Product p ON sp.product_id = p.product_id
ORDER BY p.product_name;

-- STEP 14: All orders with their status
SELECT order_number, order_status, total_amount, 
       (SELECT username FROM User WHERE user_id = customer_id) as customer_name
FROM Orders
ORDER BY order_date;
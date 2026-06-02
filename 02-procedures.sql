USE digikala;

-- 9 sql instruction here!

-- 1: decrease the quantity of products in Seller_Product table when an order is confirmed
DELIMITER //
CREATE TRIGGER decrease_inventory_on_shipping
AFTER UPDATE ON Orders
FOR EACH ROW
BEGIN
    -- Decrease stock when order moves from PENDING to PROCESSING
    IF NEW.order_status = 'PROCESSING' AND OLD.order_status = 'PENDING' THEN
        -- decrease stock for all items in this order
        UPDATE Seller_Product sp
        JOIN Order_Item oi ON sp.listing_id = oi.listing_id
        SET sp.stock_qty = sp.stock_qty - oi.quantity
        WHERE oi.order_id = NEW.order_id;
    END IF;
END //
DELIMITER ;

-- 2: restock the products if the order is cancelled
DELIMITER //
CREATE TRIGGER trg_restore_stock_on_cancel
AFTER UPDATE ON Orders
FOR EACH ROW
BEGIN
    IF NEW.order_status = 'CANCELLED' AND OLD.order_status != 'CANCELLED' THEN
        -- restore stock if order was in PROCESSING or SHIPPED
        IF OLD.order_status IN ('PROCESSING', 'SHIPPED') THEN
            UPDATE Seller_Product sp
            JOIN Order_Item oi ON sp.listing_id = oi.listing_id
            SET sp.stock_qty = sp.stock_qty + oi.quantity
            WHERE oi.order_id = NEW.order_id;
        END IF;
    END IF;
END //
DELIMITER ;

-- 3: instead of creating users and adding it to customer manually, we use this to create a user and add it to customer automatically!
-- it creates a wallet automatically too!
DELIMITER //
CREATE PROCEDURE sp_register_customer(
    IN p_username VARCHAR(50),
    IN p_email VARCHAR(100),
    IN p_phone VARCHAR(20),
    IN p_first_name VARCHAR(50),
    IN p_last_name VARCHAR(50),
    IN p_birth_date DATE
)
BEGIN
    DECLARE new_user_id INT;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Insert into User
    INSERT INTO User (username, email, phone, first_name, last_name, birth_date)
    VALUES (p_username, p_email, p_phone, p_first_name, p_last_name, p_birth_date);
    
    SET new_user_id = LAST_INSERT_ID();
    
    -- Insert into Customer
    INSERT INTO Customer (user_id, digiclub_score)
    VALUES (new_user_id, 0);
    
    -- Create Wallet
    INSERT INTO Wallet (user_id, balance) 
    VALUES (new_user_id, 0.00);
    
    COMMIT;
END //
DELIMITER ;

-- 4: instead of creating users and adding it to seller manually, we use this to create a user and add it to seller automatically!
-- it creates a wallet automatically too
DELIMITER //
CREATE PROCEDURE sp_register_seller(
    -- User fields
    IN p_username VARCHAR(50),
    IN p_email VARCHAR(100),
    IN p_phone VARCHAR(20),
    IN p_first_name VARCHAR(50),
    IN p_last_name VARCHAR(50),
    IN p_birth_date DATE,
    -- Seller-specific fields
    IN p_registration_number VARCHAR(30),
    IN p_registration_date DATE,
    IN p_store_name VARCHAR(100),
    IN p_store_description TEXT,
    IN p_seller_type ENUM('INDIVIDUAL', 'OFFICIAL'),
    IN p_satisfaction_rate DECIMAL(3,2)
)
BEGIN
    DECLARE new_user_id INT;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- 1. Insert into User
    INSERT INTO User (username, email, phone, first_name, last_name, birth_date)
    VALUES (p_username, p_email, p_phone, p_first_name, p_last_name, p_birth_date);
    
    SET new_user_id = LAST_INSERT_ID();
    
    -- 2. Insert into Seller
    INSERT INTO Seller (user_id, registration_number, registration_date, 
                       store_name, store_description, seller_type, satisfaction_rate)
    VALUES (new_user_id, p_registration_number, p_registration_date,
            p_store_name, p_store_description, p_seller_type, p_satisfaction_rate);
    
    -- 3. Create a Wallet for the seller
    INSERT INTO Wallet (user_id, balance) 
    VALUES (new_user_id, 0.00);
    
    COMMIT;
END //
DELIMITER ;

-- 5: instead of manually change balance of wallets, do it automatically after each completed transaction
DELIMITER //
CREATE TRIGGER trg_update_wallet_balance
AFTER INSERT ON Transactions
FOR EACH ROW
BEGIN
    -- only process COMPLETED transactions
    IF NEW.status = 'COMPLETED' THEN
        CASE NEW.transaction_type
            -- Add to destination
            WHEN 'DEPOSIT' THEN
                UPDATE Wallet 
                SET balance = balance + NEW.amount 
                WHERE wallet_id = NEW.destination_wallet_id;
                
            -- add to destination
            WHEN 'REFUND' THEN
                UPDATE Wallet 
                SET balance = balance + NEW.amount 
                WHERE wallet_id = NEW.destination_wallet_id;
                
            -- substract from source 
            WHEN 'WITHDRAWAL' THEN
                UPDATE Wallet 
                SET balance = balance - NEW.amount 
                WHERE wallet_id = NEW.source_wallet_id;
                
            -- subtract from source 
            WHEN 'PAYMENT' THEN
                UPDATE Wallet 
                SET balance = balance - NEW.amount 
                WHERE wallet_id = NEW.source_wallet_id;
                
            -- transfer between wallets
            WHEN 'TRANSFER' THEN
                -- Subtract from source
                UPDATE Wallet 
                SET balance = balance - NEW.amount 
                WHERE wallet_id = NEW.source_wallet_id;
                
                -- Add to destination
                UPDATE Wallet 
                SET balance = balance + NEW.amount 
                WHERE wallet_id = NEW.destination_wallet_id;
        END CASE;
    END IF;
END //
DELIMITER ;


-- -- 6: give digiclub points to customers for their delivered orders
DELIMITER //
CREATE TRIGGER trg_award_digiclub_points
AFTER UPDATE ON Orders
FOR EACH ROW
BEGIN
    DECLARE points_earned INT;
    DECLARE customer_exists INT;
    
    -- Only process when status changes to DELIVERED
    IF NEW.order_status = 'DELIVERED' AND OLD.order_status != 'DELIVERED' THEN
        
        -- Check if customer exists and is not NULL
        IF NEW.customer_id IS NOT NULL THEN
            -- Verify customer record exists
            SELECT COUNT(*) INTO customer_exists 
            FROM Customer 
            WHERE user_id = NEW.customer_id;
            
            IF customer_exists > 0 THEN
                -- Calculate points: 1 point for every 100,000 currency units
                -- Using your description rate (adjust if needed)
                SET points_earned = FLOOR(NEW.total_amount / 100000);
                
                -- Award points if any earned
                IF points_earned > 0 THEN
                    UPDATE Customer 
                    SET digiclub_score = digiclub_score + points_earned
                    WHERE user_id = NEW.customer_id;
                END IF;
            END IF;
        END IF;
    END IF;
END //
DELIMITER ;

-- -- 7: when an order is created, calculate the total price for it!
DELIMITER //
CREATE PROCEDURE sp_calculate_order_total(IN p_order_id INT)
BEGIN
    DECLARE v_subtotal DECIMAL(12,2) DEFAULT 0;
    DECLARE v_shipping DECIMAL(12,2) DEFAULT 0;
    DECLARE v_tax DECIMAL(12,2) DEFAULT 0;
    DECLARE v_total DECIMAL(12,2) DEFAULT 0;
    
    -- Calculate subtotal 
    SELECT COALESCE(SUM((unit_price - discount_amount) * quantity), 0) -- COALESCE: return the first not null in the set!
    INTO v_subtotal
    FROM Order_Item
    WHERE order_id = p_order_id;
    
    -- Get shipping and tax
    SELECT shipping_cost, tax_amount 
    INTO v_shipping, v_tax
    FROM Orders 
    WHERE order_id = p_order_id;
    
    -- Calculate total (NULL values become 0 in calculation)
    SET v_total = v_subtotal + v_shipping + v_tax;
    
    -- Update order
    UPDATE Orders 
    SET total_amount = v_total
    WHERE order_id = p_order_id;
END //
DELIMITER ;

-- 8: Recalculate order total when new item is added
DELIMITER //
CREATE TRIGGER trg_recalculate_order_total
AFTER INSERT ON Order_Item
FOR EACH ROW
BEGIN
    CALL sp_calculate_order_total(NEW.order_id);
END //
DELIMITER ;


-- 9: if a user have multiple addresses and  choose one as a defualt address, change all others to non-default!
DELIMITER //
CREATE PROCEDURE sp_set_default_address(
    IN p_user_id INT,
    IN p_address_id INT
)
BEGIN
    START TRANSACTION;
    
    -- 1. Unset ALL addresses for this user
    UPDATE Address 
    SET is_default = FALSE 
    WHERE user_id = p_user_id;
    
    -- 2. Set the specific address to TRUE
    UPDATE Address 
    SET is_default = TRUE 
    WHERE address_id = p_address_id AND user_id = p_user_id;
    
    COMMIT;
END //
DELIMITER ;




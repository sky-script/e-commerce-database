USE digikala;

-- ====== CLEAR ALL EXISTING DATA (For testing purposes) ======
SET FOREIGN_KEY_CHECKS = 0;

DROP TRIGGER IF EXISTS decrease_inventory_on_shipping;
DROP TRIGGER IF EXISTS trg_restore_stock_on_cancel;
DROP TRIGGER IF EXISTS trg_award_digiclub_points;
DROP TRIGGER IF EXISTS trg_update_wallet_balance;
DROP TRIGGER IF EXISTS trg_recalculate_order_total;


DROP PROCEDURE IF EXISTS sp_register_customer;
DROP PROCEDURE IF EXISTS sp_register_seller;
DROP PROCEDURE IF EXISTS sp_calculate_order_total;
DROP PROCEDURE IF EXISTS sp_set_default_address;


-- Delete tables with foreign keys first (children)

DELETE FROM Seller_Product WHERE listing_id > 0;
DELETE FROM Product_Variation WHERE variation_id > 0;
DELETE FROM Product_Attribute WHERE product_id > 0;
DELETE FROM Product WHERE product_id > 0;
DELETE FROM Attribute WHERE attribute_id > 0;
DELETE FROM Category WHERE category_id > 0;
DELETE FROM Transactions WHERE transaction_id > 0;
DELETE FROM Wallet WHERE wallet_id > 0;
DELETE FROM Order_Item WHERE order_item_id > 0;
DELETE FROM Orders WHERE order_id > 0;
DELETE FROM Address WHERE address_id > 0;
DELETE FROM Answer WHERE answer_id > 0;
DELETE FROM Question WHERE question_id > 0;
DELETE FROM Review WHERE review_id > 0;
DELETE FROM Image_Review WHERE image_id > 0;
DELETE FROM Image_Product WHERE image_id > 0;
DELETE FROM Image WHERE image_id > 0;
DELETE FROM Tag_Product WHERE tag_id > 0;
DELETE FROM Tag WHERE tag_id > 0;
DELETE FROM Seller WHERE user_id > 0;
DELETE FROM Customer WHERE user_id > 0;
DELETE FROM User WHERE user_id > 0;

SET FOREIGN_KEY_CHECKS = 1;

-- Reset auto-increment counters (optional, but good for consistency)
ALTER TABLE User AUTO_INCREMENT = 1;
ALTER TABLE Category AUTO_INCREMENT = 1;
ALTER TABLE Attribute AUTO_INCREMENT = 1;
ALTER TABLE Product AUTO_INCREMENT = 1;
ALTER TABLE Product_Variation AUTO_INCREMENT = 1;
ALTER TABLE Seller_Product AUTO_INCREMENT = 1;

-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;
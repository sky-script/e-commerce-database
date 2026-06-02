-- DROP / CREATE DATABASE
DROP DATABASE IF EXISTS digikala;
CREATE DATABASE digikala;
USE digikala;

-- ====== USER ====== done!
CREATE TABLE User (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    birth_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ====== CUSTOMER ====== done!
CREATE TABLE Customer (
    user_id INT PRIMARY KEY,
    digiclub_score INT DEFAULT 0,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE
);

-- ====== SELLER ====== done!
CREATE TABLE Seller (
    user_id INT PRIMARY KEY,
    registration_number VARCHAR(30) UNIQUE NOT NULL,
    registration_date DATE NOT NULL,
    store_name VARCHAR(100) NOT NULL,
    store_description TEXT,
    seller_type ENUM('INDIVIDUAL', 'OFFICIAL') NOT NULL,
    satisfaction_rate DECIMAL(3,2) CHECK (satisfaction_rate BETWEEN 0 AND 1),
    is_verified BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE
);

-- ====== CATEGORY ====== done!
CREATE TABLE Category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    parent_category_id INT NULL,
    category_name VARCHAR(100) NOT NULL,
    FOREIGN KEY (parent_category_id) REFERENCES Category(category_id) ON DELETE CASCADE
);

-- ====== ATTRIBUTE ====== done!
CREATE TABLE Attribute (
    attribute_id INT AUTO_INCREMENT PRIMARY KEY,
    attribute_name VARCHAR(100) NOT NULL,  -- removed UNIQUE per your request
    attribute_type ENUM('TEXT', 'NUMBER', 'BOOLEAN', 'SELECT') NOT NULL DEFAULT 'TEXT',
    unit VARCHAR(20) NULL
);

-- ====== CATEGORY-ATTRIBUTE ====== done!
CREATE TABLE Category_Attribute (
    category_id INT NOT NULL,
    attribute_id INT NOT NULL,
    is_required BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (category_id, attribute_id),
    FOREIGN KEY (category_id) REFERENCES Category(category_id) ON DELETE CASCADE,
    FOREIGN KEY (attribute_id) REFERENCES Attribute(attribute_id) ON DELETE CASCADE
);

-- ====== PRODUCT ====== done
CREATE TABLE Product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    product_code VARCHAR(50) UNIQUE NOT NULL,
    product_name VARCHAR(200) NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES Category(category_id) ON DELETE CASCADE
);

-- ====== PRODUCT-ATTRIBUTE VALUES ====== done
CREATE TABLE Product_Attribute (
    product_id INT NOT NULL,
    attribute_id INT NOT NULL,
    attribute_value TEXT NOT NULL,
    PRIMARY KEY (product_id, attribute_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE,
    FOREIGN KEY (attribute_id) REFERENCES Attribute(attribute_id) ON DELETE CASCADE
);

-- ====== PRODUCT VARIATIONS ====== done!
CREATE TABLE Product_Variation (
    variation_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    variation_name VARCHAR(100) NOT NULL,
    sku VARCHAR(50) UNIQUE NOT NULL,
    additional_price DECIMAL(12,2) DEFAULT 0.00,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE
);

-- ====== SELLER_PRODUCT (Listing) - multi-seller support ====== done!
CREATE TABLE Seller_Product (
    listing_id INT AUTO_INCREMENT PRIMARY KEY,
    seller_id INT NOT NULL,
    product_id INT NOT NULL,
    variation_id INT NULL, -- null means generic product-level listing
    seller_sku VARCHAR(80) NULL,
    price DECIMAL(12,2) NOT NULL,
    stock_qty INT DEFAULT 0,
    status ENUM('ACTIVE','PAUSED','REMOVED') DEFAULT 'ACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE KEY unique_seller_product (seller_id, product_id, variation_id),
    FOREIGN KEY (seller_id) REFERENCES Seller(user_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE,
    FOREIGN KEY (variation_id) REFERENCES Product_Variation(variation_id) ON DELETE SET NULL
);

-- ====== ADDRESS ======
CREATE TABLE Address (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL, 
    address_name VARCHAR(100) NOT NULL, 
    phone_number VARCHAR(20),
    postal_code VARCHAR(20) NOT NULL,
    province VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    exact_address TEXT NOT NULL,
    house_number VARCHAR(20),
    is_default BOOLEAN DEFAULT FALSE,
    INDEX idx_user_address (user_id),
    INDEX idx_default (user_id, is_default),
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE
);

-- ====== ORDERS ======
CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    order_number VARCHAR(50) UNIQUE NOT NULL,
    customer_id INT NULL, -- nullable so history remains if customer removed
    order_status ENUM('PENDING', 'PROCESSING', 'SHIPPED', 'DELIVERED', 'CANCELLED', 'RETURNED') DEFAULT 'PENDING',
    total_amount DECIMAL(12,2) DEFAULT 0,
    shipping_cost DECIMAL(12,2) DEFAULT 0.00,
    tax_amount DECIMAL(12,2) DEFAULT 0.00,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estimated_delivery_date DATE,
    actual_delivery_date DATE,
    shipping_address_id INT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customer(user_id) ON DELETE SET NULL,
    FOREIGN KEY (shipping_address_id) REFERENCES Address(address_id) ON DELETE SET NULL
);

-- ====== ORDER ITEMS ======
-- Order_Item links to listing (seller_product) to support multi-seller fulfillment
CREATE TABLE Order_Item (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    listing_id INT NOT NULL, -- seller_product listing
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(12,2) NOT NULL,
    discount_amount DECIMAL(12,2) DEFAULT 0.00,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (listing_id) REFERENCES Seller_Product(listing_id) ON DELETE RESTRICT
);

-- ====== WALLET ======
CREATE TABLE Wallet (
    wallet_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE, -- One wallet per user
    balance DECIMAL(12,2) DEFAULT 0.00,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE,
    CONSTRAINT chk_balance_non_negative CHECK (balance >= 0)
);

-- ====== WALLET TRANSACTION ======
CREATE TABLE Transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_type ENUM('DEPOSIT', 'WITHDRAWAL', 'PAYMENT', 'REFUND', 'TRANSFER') NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    source_wallet_id INT NULL,
    destination_wallet_id INT NULL,
    description VARCHAR(255),
    status ENUM('PENDING', 'COMPLETED', 'FAILED', 'CANCELLED') DEFAULT 'PENDING',
    reference_id INT,
    FOREIGN KEY (source_wallet_id) REFERENCES Wallet(wallet_id) ON DELETE SET NULL,
    FOREIGN KEY (destination_wallet_id) REFERENCES Wallet(wallet_id) ON DELETE SET NULL,
    FOREIGN KEY (reference_id) REFERENCES Orders(order_id)  ON DELETE SET NULL
);



##### ===== from here to end, I haven't added data to tables yet ==== #####

-- ====== TAG ======
CREATE TABLE Tag (
    tag_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE Tag_Product (
    tag_id INT NOT NULL,
    product_id INT NOT NULL,
    PRIMARY KEY (tag_id, product_id),
    FOREIGN KEY (tag_id) REFERENCES Tag(tag_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE
);



-- ====== REVIEW ======
CREATE TABLE Review (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    user_id INT NULL, -- keep reviews if user deleted
    order_item_id INT NULL, -- optional, verification of purchase
    title VARCHAR(200),
    content TEXT NOT NULL,
    score TINYINT NOT NULL CHECK (score >= 1 AND score <= 5),
    has_media BOOLEAN DEFAULT FALSE,
    helpful_count INT DEFAULT 0,
    not_helpful_count INT DEFAULT 0,
    is_verified_purchase BOOLEAN DEFAULT FALSE,
    status ENUM('PENDING', 'APPROVED', 'REJECTED') DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE SET NULL,
    FOREIGN KEY (order_item_id) REFERENCES Order_Item(order_item_id) ON DELETE SET NULL,
    UNIQUE KEY unique_user_product_review (user_id, product_id)
);

-- ====== QUESTION ======
CREATE TABLE Question (
    question_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    user_id INT NULL,
    question_text TEXT NOT NULL,
    is_anonymous BOOLEAN DEFAULT FALSE,
    helpful_count INT DEFAULT 0,
    status ENUM('PENDING', 'ANSWERED', 'CLOSED') DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE SET NULL
);

-- ====== ANSWER ======
CREATE TABLE Answer (
    answer_id INT AUTO_INCREMENT PRIMARY KEY,
    question_id INT NOT NULL,
    user_id INT NULL,
    answer_text TEXT NOT NULL,
    is_seller_answer BOOLEAN DEFAULT FALSE,
    is_best_answer BOOLEAN DEFAULT FALSE,
    helpful_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (question_id) REFERENCES Question(question_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE SET NULL
);

-- ====== IMAGE ======
CREATE TABLE Image (
    image_id INT AUTO_INCREMENT PRIMARY KEY,
    url VARCHAR(500) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Image_Product (
    image_id INT NOT NULL,
    product_id INT NOT NULL,
    PRIMARY KEY (image_id, product_id),
    FOREIGN KEY (image_id) REFERENCES Image(image_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE
);

CREATE TABLE Image_Review (
    image_id INT NOT NULL,
    review_id INT NOT NULL,
    PRIMARY KEY (image_id, review_id),
    FOREIGN KEY (image_id) REFERENCES Image(image_id) ON DELETE CASCADE,
    FOREIGN KEY (review_id) REFERENCES Review(review_id) ON DELETE CASCADE
);



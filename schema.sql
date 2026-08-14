-- Smart Business AI — MySQL Database Schema
-- Run this file to set up the database:
--   mysql -u root -p < schema.sql

CREATE DATABASE IF NOT EXISTS smart_business_ai CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE smart_business_ai;

-- ── Categories ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS categories (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ── Products ───────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS products (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    name             VARCHAR(200) NOT NULL,
    sku              VARCHAR(50)  NOT NULL UNIQUE,
    category_id      INT REFERENCES categories(id),
    description      TEXT,
    unit             VARCHAR(30)  NOT NULL DEFAULT 'pcs',
    cost_price       DECIMAL(12,2) NOT NULL DEFAULT 0,
    selling_price    DECIMAL(12,2) NOT NULL DEFAULT 0,
    stock_quantity   INT          NOT NULL DEFAULT 0,
    reorder_level    INT          NOT NULL DEFAULT 10,
    reorder_quantity INT          NOT NULL DEFAULT 50,
    is_active        TINYINT(1)   NOT NULL DEFAULT 1,
    created_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_sku (sku),
    INDEX idx_category (category_id),
    INDEX idx_stock (stock_quantity)
) ENGINE=InnoDB;

-- ── Stock Movements ────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS stock_movements (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    product_id    INT NOT NULL REFERENCES products(id),
    movement_type ENUM('IN','OUT','ADJUSTMENT') NOT NULL,
    quantity      INT NOT NULL,
    reference     VARCHAR(100),
    notes         TEXT,
    created_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_product (product_id),
    INDEX idx_date (created_at)
) ENGINE=InnoDB;

-- ── Customers ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS customers (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    name             VARCHAR(200) NOT NULL,
    phone            VARCHAR(20),
    email            VARCHAR(150),
    address          TEXT,
    city             VARCHAR(100),
    notes            TEXT,
    total_purchases  DECIMAL(14,2) DEFAULT 0,
    is_active        TINYINT(1) NOT NULL DEFAULT 1,
    created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_name (name),
    INDEX idx_phone (phone)
) ENGINE=InnoDB;

-- ── Sales ──────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS sales (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    invoice_number VARCHAR(30) NOT NULL UNIQUE,
    customer_id    INT REFERENCES customers(id),
    sale_date      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    subtotal       DECIMAL(14,2) DEFAULT 0,
    discount       DECIMAL(14,2) DEFAULT 0,
    tax            DECIMAL(14,2) DEFAULT 0,
    total_amount   DECIMAL(14,2) DEFAULT 0,
    payment_method ENUM('CASH','CARD','TRANSFER','CREDIT') DEFAULT 'CASH',
    payment_status ENUM('PAID','PARTIAL','UNPAID') DEFAULT 'PAID',
    amount_paid    DECIMAL(14,2) DEFAULT 0,
    notes          TEXT,
    created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_invoice (invoice_number),
    INDEX idx_customer (customer_id),
    INDEX idx_date (sale_date),
    INDEX idx_status (payment_status)
) ENGINE=InnoDB;

-- ── Sale Items ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS sale_items (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    sale_id     INT NOT NULL REFERENCES sales(id) ON DELETE CASCADE,
    product_id  INT NOT NULL REFERENCES products(id),
    quantity    INT          NOT NULL,
    unit_price  DECIMAL(12,2) NOT NULL,
    discount    DECIMAL(12,2) DEFAULT 0,
    total_price DECIMAL(12,2) NOT NULL,
    INDEX idx_sale (sale_id),
    INDEX idx_product (product_id)
) ENGINE=InnoDB;

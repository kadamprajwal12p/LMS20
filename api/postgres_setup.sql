-- PostgreSQL Database Setup for Replit
-- This file creates all necessary tables including the sales table

-- Drop tables if they exist (for clean setup)
DROP TABLE IF EXISTS sales CASCADE;
DROP TABLE IF EXISTS license_usage_logs CASCADE;
DROP TABLE IF EXISTS notification_settings CASCADE;
DROP TABLE IF EXISTS email_notifications CASCADE;
DROP TABLE IF EXISTS license_allocations CASCADE;
DROP TABLE IF EXISTS license_purchases CASCADE;
DROP TABLE IF EXISTS tools CASCADE;
DROP TABLE IF EXISTS vendors CASCADE;
DROP TABLE IF EXISTS clients CASCADE;
DROP TABLE IF EXISTS currencies CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- Extension for UUID generation
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table
CREATE TABLE users (
    id CHAR(36) PRIMARY KEY DEFAULT gen_random_uuid()::text,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'user' CHECK (role IN ('admin', 'accounts', 'user')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);

-- Currencies table
CREATE TABLE currencies (
    id CHAR(36) PRIMARY KEY DEFAULT gen_random_uuid()::text,
    code VARCHAR(10) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    symbol VARCHAR(10) NOT NULL,
    exchange_rate_to_inr DECIMAL(10,4) NOT NULL DEFAULT 1.0000,
    is_default BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_currencies_code ON currencies(code);

-- Clients table
CREATE TABLE clients (
    id CHAR(36) PRIMARY KEY DEFAULT gen_random_uuid()::text,
    user_id CHAR(36) NOT NULL,
    name VARCHAR(255) NOT NULL,
    contact_person VARCHAR(255),
    email VARCHAR(255),
    phone VARCHAR(50),
    company_name VARCHAR(255),
    gst_treatment VARCHAR(100),
    source_of_supply VARCHAR(100),
    gst VARCHAR(50),
    currency_id CHAR(36),
    address TEXT,
    document_path VARCHAR(500),
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (currency_id) REFERENCES currencies(id) ON DELETE SET NULL
);
CREATE INDEX idx_clients_user_id ON clients(user_id);
CREATE INDEX idx_clients_name ON clients(name);

-- Vendors table
CREATE TABLE vendors (
    id CHAR(36) PRIMARY KEY DEFAULT gen_random_uuid()::text,
    name VARCHAR(255) NOT NULL,
    contact_person VARCHAR(255),
    email VARCHAR(255),
    phone VARCHAR(50),
    address TEXT,
    company_name VARCHAR(255),
    gst_treatment VARCHAR(100),
    source_of_supply VARCHAR(100),
    gst VARCHAR(50),
    currency_id CHAR(36),
    mode_of_payment VARCHAR(100),
    amount DECIMAL(15,2),
    quantity INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (currency_id) REFERENCES currencies(id) ON DELETE SET NULL
);
CREATE INDEX idx_vendors_name ON vendors(name);

-- License Purchases table
CREATE TABLE license_purchases (
    id CHAR(36) PRIMARY KEY DEFAULT gen_random_uuid()::text,
    user_id CHAR(36),
    client_id CHAR(36),
    tool_name VARCHAR(255) NOT NULL,
    make VARCHAR(255),
    model VARCHAR(255),
    version VARCHAR(100),
    vendor VARCHAR(255),
    cost_per_user DECIMAL(10,2) NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    total_cost DECIMAL(10,2) NOT NULL,
    total_cost_inr DECIMAL(10,2),
    purchase_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expiration_date TIMESTAMP NOT NULL,
    invoice_no VARCHAR(100),
    serial_no VARCHAR(255) UNIQUE,
    currency_code VARCHAR(10) DEFAULT 'INR',
    original_amount DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL
);
CREATE INDEX idx_license_purchases_user_id ON license_purchases(user_id);
CREATE INDEX idx_license_purchases_tool_name ON license_purchases(tool_name);

-- Create a VIEW named 'licenses' that points to 'license_purchases'
CREATE OR REPLACE VIEW licenses AS SELECT * FROM license_purchases;

-- Sales table
CREATE TABLE sales (
    id CHAR(36) PRIMARY KEY DEFAULT gen_random_uuid()::text,
    user_id CHAR(36) NOT NULL,
    client_id CHAR(36) NOT NULL,
    purchase_id CHAR(36) NOT NULL,
    tool_name VARCHAR(255) NOT NULL,
    vendor VARCHAR(255),
    invoice_no VARCHAR(100),
    quantity INT NOT NULL DEFAULT 1,
    purchase_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    purchase_gst DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    total_purchase_cost DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    selling_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    selling_gst DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    total_selling_price DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    net_gst_paid DECIMAL(15,2) DEFAULT 0.00,
    margin DECIMAL(15,2) DEFAULT 0.00,
    sale_date DATE NOT NULL,
    expiry_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE,
    FOREIGN KEY (purchase_id) REFERENCES license_purchases(id) ON DELETE CASCADE
);
CREATE INDEX idx_sales_user_id ON sales(user_id);
CREATE INDEX idx_sales_client_id ON sales(client_id);
CREATE INDEX idx_sales_purchase_id ON sales(purchase_id);
CREATE INDEX idx_sales_invoice_no ON sales(invoice_no);
CREATE INDEX idx_sales_sale_date ON sales(sale_date);

-- Insert default user if not exists
INSERT INTO users (id, email, password, role)
VALUES ('F732991F-1807-4ACB-8708-EB70478FA378', 'admin@example.com', '$2y$10$abcdefghijklmnopqrstuv', 'admin')
ON CONFLICT (email) DO NOTHING;

-- Insert default currencies
INSERT INTO currencies (code, name, symbol, exchange_rate_to_inr, is_default) 
VALUES 
    ('INR', 'Indian Rupee', '₹', 1.0000, TRUE),
    ('USD', 'US Dollar', '$', 83.12, FALSE),
    ('EUR', 'Euro', '€', 90.45, FALSE),
    ('GBP', 'British Pound', '£', 105.23, FALSE),
    ('CNY', 'Chinese Yuan', '¥', 11.47, FALSE)
ON CONFLICT (code) DO NOTHING;

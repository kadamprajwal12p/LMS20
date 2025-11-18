-- =====================================================
-- Complete Database Schema for License Management System
-- Database: cybaemtechnet_LMS_Project
-- =====================================================

-- Use the database
USE cybaemtechnet_LMS_Project;

-- Drop tables if they exist (for clean setup)
DROP TABLE IF EXISTS sales;
DROP TABLE IF EXISTS license_usage_logs;
DROP TABLE IF EXISTS notification_settings;
DROP TABLE IF EXISTS email_notifications;
DROP TABLE IF EXISTS email_notification_log;
DROP TABLE IF EXISTS license_allocations;
DROP TABLE IF EXISTS license_purchases;
DROP TABLE IF EXISTS tools;
DROP TABLE IF EXISTS vendors;
DROP TABLE IF EXISTS clients;
DROP TABLE IF EXISTS currencies;
DROP TABLE IF EXISTS user_roles;
DROP TABLE IF EXISTS users;

-- =====================================================
-- 1. Users Table
-- =====================================================
CREATE TABLE users (
    id VARCHAR(36) PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL DEFAULT 'user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_users_email (email),
    INDEX idx_users_role (role)
);

-- =====================================================
-- 2. User Roles Table
-- =====================================================
CREATE TABLE user_roles (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    role VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_roles_user_id (user_id)
);

-- =====================================================
-- 3. Currencies Table
-- =====================================================
CREATE TABLE currencies (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(10) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    symbol VARCHAR(10) NOT NULL,
    exchange_rate_to_inr DECIMAL(10,4) NOT NULL DEFAULT 1.0000,
    is_default BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_currencies_code (code)
);

-- =====================================================
-- 4. Clients Table
-- =====================================================
CREATE TABLE clients (
    id VARCHAR(36) PRIMARY KEY,
    serial_no INT UNIQUE AUTO_INCREMENT,
    user_id VARCHAR(36) NOT NULL,
    name VARCHAR(255) NOT NULL,
    contact_person VARCHAR(255),
    phone VARCHAR(50),
    email VARCHAR(255),
    address TEXT,
    company_name VARCHAR(255),
    gst_treatment VARCHAR(100),
    source_of_supply VARCHAR(100),
    gst VARCHAR(50),
    currency_id INT,
    mode_of_payment VARCHAR(100),
    amount DECIMAL(15,2),
    quantity INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (currency_id) REFERENCES currencies(id) ON DELETE SET NULL,
    INDEX idx_clients_user_id (user_id),
    INDEX idx_clients_name (name),
    INDEX idx_clients_currency_id (currency_id)
);

-- =====================================================
-- 5. Vendors Table
-- =====================================================
CREATE TABLE vendors (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    contact_person VARCHAR(255),
    email VARCHAR(255),
    phone VARCHAR(50),
    address TEXT,
    company_name VARCHAR(255),
    gst_treatment VARCHAR(100),
    source_of_supply VARCHAR(100),
    gst VARCHAR(50),
    currency_id INT,
    mode_of_payment VARCHAR(100),
    amount DECIMAL(15,2),
    quantity INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (currency_id) REFERENCES currencies(id) ON DELETE SET NULL,
    INDEX idx_vendors_name (name),
    INDEX idx_vendors_currency_id (currency_id)
);

-- =====================================================
-- 6. Tools Table
-- =====================================================
CREATE TABLE tools (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    vendor VARCHAR(255),
    cost_per_user DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_tools_name (name),
    INDEX idx_tools_vendor (vendor)
);

-- =====================================================
-- 7. License Purchases Table
-- =====================================================
CREATE TABLE license_purchases (
    id VARCHAR(36) PRIMARY KEY,
    client_id VARCHAR(36),
    user_id VARCHAR(36),
    tool_name VARCHAR(255) NOT NULL,
    make VARCHAR(255),
    model VARCHAR(255),
    version VARCHAR(100),
    vendor VARCHAR(255),
    purchase_date DATE NOT NULL,
    expiration_date DATE NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    cost_per_user DECIMAL(15,2) NOT NULL,
    total_cost DECIMAL(15,2) NOT NULL,
    total_cost_inr DECIMAL(15,2),
    invoice_no VARCHAR(100),
    serial_no VARCHAR(100),
    currency_code VARCHAR(10) DEFAULT 'INR',
    original_amount DECIMAL(15,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL,
    INDEX idx_license_purchases_user_id (user_id),
    INDEX idx_license_purchases_client_id (client_id),
    INDEX idx_license_purchases_tool_name (tool_name),
    INDEX idx_license_purchases_vendor (vendor),
    INDEX idx_license_purchases_expiration (expiration_date)
);

-- =====================================================
-- 8. Sales Table
-- =====================================================
CREATE TABLE sales (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    client_id VARCHAR(36),
    purchase_id VARCHAR(36),
    tool_name VARCHAR(255) NOT NULL,
    vendor VARCHAR(255),
    invoice_no VARCHAR(100) NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    purchase_amount DECIMAL(15,2) NOT NULL,
    purchase_gst DECIMAL(15,2) DEFAULT 0.00,
    total_purchase_cost DECIMAL(15,2) NOT NULL,
    selling_amount DECIMAL(15,2) NOT NULL,
    selling_gst DECIMAL(15,2) DEFAULT 0.00,
    total_selling_price DECIMAL(15,2) NOT NULL,
    net_gst_paid DECIMAL(15,2) DEFAULT 0.00,
    margin DECIMAL(15,2) DEFAULT 0.00,
    sale_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_sales_user_id (user_id),
    INDEX idx_sales_client_id (client_id),
    INDEX idx_sales_purchase_id (purchase_id),
    INDEX idx_sales_invoice_no (invoice_no),
    INDEX idx_sales_sale_date (sale_date)
);

-- =====================================================
-- 9. License Allocations Table
-- =====================================================
CREATE TABLE license_allocations (
    id VARCHAR(36) PRIMARY KEY,
    purchase_id VARCHAR(36),
    assigned_to VARCHAR(255) NOT NULL,
    allocated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (purchase_id) REFERENCES license_purchases(id) ON DELETE CASCADE,
    INDEX idx_license_allocations_purchase_id (purchase_id),
    INDEX idx_license_allocations_status (status)
);

-- =====================================================
-- 10. Email Notifications Table
-- =====================================================
CREATE TABLE email_notifications (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36),
    license_id VARCHAR(36),
    notification_type VARCHAR(50) NOT NULL,
    email_sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    email_status VARCHAR(50) NOT NULL DEFAULT 'sent',
    email_subject VARCHAR(500) NOT NULL,
    email_body TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (license_id) REFERENCES license_purchases(id) ON DELETE CASCADE,
    INDEX idx_email_notifications_user_id (user_id),
    INDEX idx_email_notifications_license_id (license_id),
    INDEX idx_email_notifications_type (notification_type)
);

-- =====================================================
-- 11. Email Notification Log Table
-- =====================================================
CREATE TABLE email_notification_log (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36),
    license_id VARCHAR(36),
    notification_type VARCHAR(50) NOT NULL,
    email_status VARCHAR(50) NOT NULL,
    sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (license_id) REFERENCES license_purchases(id) ON DELETE CASCADE,
    INDEX idx_email_log_user_id (user_id),
    INDEX idx_email_log_license_id (license_id)
);

-- =====================================================
-- 12. Notification Settings Table
-- =====================================================
CREATE TABLE notification_settings (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) UNIQUE,
    email_notifications_enabled BOOLEAN DEFAULT TRUE,
    notification_days VARCHAR(50) DEFAULT '30,15,5,1,0',
    notification_time TIME DEFAULT '09:00:00',
    timezone VARCHAR(50) DEFAULT 'UTC',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_notification_settings_user_id (user_id)
);

-- =====================================================
-- 13. License Usage Logs Table
-- =====================================================
CREATE TABLE license_usage_logs (
    id VARCHAR(36) PRIMARY KEY,
    license_id VARCHAR(36),
    user_id VARCHAR(36),
    ip_address VARCHAR(45),
    user_agent TEXT,
    accessed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (license_id) REFERENCES license_purchases(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_license_usage_logs_license_id (license_id),
    INDEX idx_license_usage_logs_user_id (user_id),
    INDEX idx_license_usage_logs_accessed_at (accessed_at)
);

-- =====================================================
-- Insert Default Data
-- =====================================================

-- Insert default users (password is 'password')
INSERT INTO users (id, email, password, role) VALUES 
(UUID(), 'rohan.bhosale@cybaemtech.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin'),
(UUID(), 'accounts@cybaemtech.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'accounts');

-- Insert default currencies
INSERT INTO currencies (code, name, symbol, exchange_rate_to_inr, is_default) VALUES 
('INR', 'Indian Rupee', '₹', 1.0000, TRUE),
('USD', 'US Dollar', '$', 83.50, FALSE),
('EUR', 'Euro', '€', 90.25, FALSE),
('GBP', 'British Pound', '£', 105.50, FALSE),
('AED', 'UAE Dirham', 'د.إ', 22.75, FALSE),
('CNY', 'Chinese Yuan', '¥', 11.47, FALSE);

-- =====================================================
-- Show all created tables
-- =====================================================
SHOW TABLES;

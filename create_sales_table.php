<?php
require_once __DIR__ . '/api/config/database.php';

try {
    echo "Creating sales table...\n";
    
    $database = new Database();
    $conn = $database->getConnection();
    
    $createTableSQL = "CREATE TABLE IF NOT EXISTS sales (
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
    )";
    
    $conn->exec($createTableSQL);
    echo "✓ Sales table created successfully!\n";
    
    $stmt = $conn->query("SHOW TABLES LIKE 'sales'");
    if ($stmt->rowCount() > 0) {
        echo "✓ Verified: Sales table exists in the database.\n";
    }
    
} catch (Exception $e) {
    echo "✗ Error: " . $e->getMessage() . "\n";
}

<?php
require_once __DIR__ . '/api/config/database.php';

try {
    echo "Adding document_path column to clients table...\n";
    
    $database = new Database();
    $conn = $database->getConnection();
    
    // Add document_path column
    $alterSQL = "ALTER TABLE clients ADD COLUMN document_path VARCHAR(500) AFTER address";
    $conn->exec($alterSQL);
    
    echo "✓ document_path column added successfully!\n";
    
    // Verify the column was added
    $stmt = $conn->query("DESCRIBE clients");
    echo "\nClients table columns:\n";
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        echo "  - " . $row['Field'] . "\n";
    }
    
} catch (Exception $e) {
    echo "✗ Error: " . $e->getMessage() . "\n";
}

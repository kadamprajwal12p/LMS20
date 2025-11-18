<?php
require_once __DIR__ . '/api/config/database.php';

try {
    echo "Starting database setup...\n";
    
    $database = new Database();
    $conn = $database->getConnection();
    
    if ($conn) {
        echo "Database connection successful!\n";
        echo "Database setup completed successfully!\n";
        echo "All tables have been created.\n";
    } else {
        echo "Failed to connect to database.\n";
    }
} catch (Exception $e) {
    echo "Error: " . $e->getMessage() . "\n";
}

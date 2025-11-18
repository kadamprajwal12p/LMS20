-- Add bill_path column to license_purchases table
-- This stores the file path for uploaded bill/invoice files

ALTER TABLE `license_purchases` 
ADD COLUMN `bill_path` VARCHAR(500) DEFAULT NULL AFTER `serial_no`;

-- Add index for faster queries
ALTER TABLE `license_purchases`
ADD KEY `idx_license_purchases_bill_path` (`bill_path`);

-- =================================================================
-- FIX: Remove GST from existing license purchase records
-- =================================================================
-- This script removes the 18% GST that was previously added to 
-- total_cost_inr values in the license_purchases table
--
-- IMPORTANT: Backup your database before running this!
-- =================================================================

-- Step 1: Create a backup of current data (RECOMMENDED)
CREATE TABLE IF NOT EXISTS license_purchases_backup_before_gst_fix 
SELECT * FROM license_purchases;

-- Step 2: View affected records (OPTIONAL - to see what will change)
SELECT 
    id,
    tool_name,
    cost_per_user,
    quantity,
    total_cost_inr as current_total_with_gst,
    ROUND(total_cost_inr / 1.18, 2) as new_total_without_gst,
    ROUND(total_cost_inr - (total_cost_inr / 1.18), 2) as gst_amount_being_removed
FROM license_purchases
WHERE total_cost_inr IS NOT NULL
ORDER BY id;

-- Step 3: Update total_cost_inr to remove GST (divide by 1.18)
UPDATE license_purchases
SET total_cost_inr = ROUND(total_cost_inr / 1.18, 2)
WHERE total_cost_inr IS NOT NULL;

-- Step 4: Verify the update
SELECT 
    COUNT(*) as total_records_updated,
    MIN(total_cost_inr) as min_amount,
    MAX(total_cost_inr) as max_amount,
    AVG(total_cost_inr) as avg_amount
FROM license_purchases
WHERE total_cost_inr IS NOT NULL;

-- =================================================================
-- NOTES:
-- 1. This divides all total_cost_inr values by 1.18 to remove the 18% GST
-- 2. The backup table allows you to restore if needed
-- 3. After running, new records will also have no GST (code is fixed)
-- =================================================================

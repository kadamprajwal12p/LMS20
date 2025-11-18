<?php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../utils/Response.php';
require_once __DIR__ . '/../utils/Auth.php';

class SalesController {
    private $conn;
    
    public function __construct() {
        $database = new Database();
        $this->conn = $database->getConnection();
    }
    
    public function index() {
        try {
            $userId = Auth::getUserId();
            if (!$userId) {
                Response::unauthorized('Authentication required');
                return;
            }
            
            $sql = "SELECT s.*, c.name as client_name, c.email as client_email, c.phone as client_phone
                    FROM sales s
                    LEFT JOIN clients c ON s.client_id = c.id
                    WHERE s.user_id = :user_id
                    ORDER BY s.created_at DESC";
            $stmt = $this->conn->prepare($sql);
            $stmt->bindParam(':user_id', $userId);
            $stmt->execute();
            $sales = $stmt->fetchAll(PDO::FETCH_ASSOC);
            
            Response::success($sales, 'Sales retrieved successfully');
        } catch (PDOException $e) {
            error_log("Get sales error: " . $e->getMessage());
            Response::error('Failed to fetch sales: ' . $e->getMessage());
        }
    }
    
    public function show($id) {
        try {
            $userId = Auth::getUserId();
            if (!$userId) {
                Response::unauthorized('Authentication required');
                return;
            }
            
            $sql = "SELECT s.*, c.name as client_name, c.email as client_email, c.phone as client_phone
                    FROM sales s
                    LEFT JOIN clients c ON s.client_id = c.id
                    WHERE s.id = :id AND s.user_id = :user_id";
            $stmt = $this->conn->prepare($sql);
            $stmt->bindParam(':id', $id);
            $stmt->bindParam(':user_id', $userId);
            $stmt->execute();
            $sale = $stmt->fetch(PDO::FETCH_ASSOC);
            
            if ($sale) {
                Response::success($sale, 'Sale retrieved successfully');
            } else {
                Response::notFound('Sale not found');
            }
        } catch (PDOException $e) {
            error_log("Get sale error: " . $e->getMessage());
            Response::error('Failed to fetch sale: ' . $e->getMessage());
        }
    }
    
    public function store() {
        try {
            $userId = Auth::getUserId();
            if (!$userId) {
                Response::unauthorized('Authentication required');
                return;
            }
            
            $data = json_decode(file_get_contents("php://input"), true);
            
            if (!isset($data['client_id']) || !isset($data['purchase_id']) || !isset($data['selling_amount']) || !isset($data['quantity'])) {
                Response::error('Missing required fields');
                return;
            }
            
            $this->conn->beginTransaction();
            
            $checkPurchaseSql = "SELECT * FROM license_purchases WHERE id = :purchase_id AND user_id = :user_id";
            $checkStmt = $this->conn->prepare($checkPurchaseSql);
            $checkStmt->bindParam(':purchase_id', $data['purchase_id']);
            $checkStmt->bindParam(':user_id', $userId);
            $checkStmt->execute();
            $purchase = $checkStmt->fetch(PDO::FETCH_ASSOC);
            
            if (!$purchase) {
                $this->conn->rollBack();
                Response::error('Purchase not found');
                return;
            }
            
            if ($purchase['quantity'] < $data['quantity']) {
                $this->conn->rollBack();
                Response::error('Insufficient quantity in stock. Available: ' . $purchase['quantity']);
                return;
            }
            
            $saleId = $this->generateUUID();
            $sql = "INSERT INTO sales (
                        id, user_id, client_id, purchase_id, tool_name, vendor, invoice_no,
                        quantity, purchase_amount, purchase_gst, total_purchase_cost,
                        selling_amount, selling_gst, total_selling_price, net_gst_paid,
                        margin, sale_date, created_at, updated_at
                    ) VALUES (
                        :id, :user_id, :client_id, :purchase_id, :tool_name, :vendor, :invoice_no,
                        :quantity, :purchase_amount, :purchase_gst, :total_purchase_cost,
                        :selling_amount, :selling_gst, :total_selling_price, :net_gst_paid,
                        :margin, :sale_date, NOW(), NOW()
                    )";
            
            $stmt = $this->conn->prepare($sql);
            $stmt->bindParam(':id', $saleId);
            $stmt->bindParam(':user_id', $userId);
            $stmt->bindParam(':client_id', $data['client_id']);
            $stmt->bindParam(':purchase_id', $data['purchase_id']);
            $stmt->bindParam(':tool_name', $data['tool_name']);
            $stmt->bindParam(':vendor', $data['vendor']);
            $invoiceNo = isset($data['invoice_no']) ? $data['invoice_no'] : null;
            $stmt->bindParam(':invoice_no', $invoiceNo);
            $stmt->bindParam(':quantity', $data['quantity']);
            $stmt->bindParam(':purchase_amount', $data['purchase_amount']);
            $stmt->bindParam(':purchase_gst', $data['purchase_gst']);
            $stmt->bindParam(':total_purchase_cost', $data['total_purchase_cost']);
            $stmt->bindParam(':selling_amount', $data['selling_amount']);
            $stmt->bindParam(':selling_gst', $data['selling_gst']);
            $stmt->bindParam(':total_selling_price', $data['total_selling_price']);
            $stmt->bindParam(':net_gst_paid', $data['net_gst_paid']);
            $stmt->bindParam(':margin', $data['margin']);
            $saleDate = isset($data['sale_date']) ? $data['sale_date'] : date('Y-m-d');
            $stmt->bindParam(':sale_date', $saleDate);
            $stmt->execute();
            
            $newQuantity = $purchase['quantity'] - $data['quantity'];
            $updatePurchaseSql = "UPDATE license_purchases SET quantity = :quantity, updated_at = NOW() WHERE id = :id";
            $updateStmt = $this->conn->prepare($updatePurchaseSql);
            $updateStmt->bindParam(':quantity', $newQuantity);
            $updateStmt->bindParam(':id', $data['purchase_id']);
            $updateStmt->execute();
            
            $this->conn->commit();
            
            Response::success(['id' => $saleId], 'Sale created successfully', 201);
        } catch (PDOException $e) {
            if ($this->conn->inTransaction()) {
                $this->conn->rollBack();
            }
            error_log("Create sale error: " . $e->getMessage());
            Response::error('Failed to create sale: ' . $e->getMessage());
        }
    }
    
    public function update($id) {
        try {
            $userId = Auth::getUserId();
            if (!$userId) {
                Response::unauthorized('Authentication required');
                return;
            }
            
            $data = json_decode(file_get_contents("php://input"), true);
            
            $checkSql = "SELECT * FROM sales WHERE id = :id AND user_id = :user_id";
            $checkStmt = $this->conn->prepare($checkSql);
            $checkStmt->bindParam(':id', $id);
            $checkStmt->bindParam(':user_id', $userId);
            $checkStmt->execute();
            $sale = $checkStmt->fetch(PDO::FETCH_ASSOC);
            
            if (!$sale) {
                Response::notFound('Sale not found');
                return;
            }
            
            $fields = [];
            $params = [':id' => $id, ':user_id' => $userId];
            
            $allowedFields = ['client_id', 'invoice_no', 'selling_amount', 'selling_gst', 
                            'total_selling_price', 'net_gst_paid', 'margin', 'sale_date'];
            
            foreach ($allowedFields as $field) {
                if (isset($data[$field])) {
                    $fields[] = "$field = :$field";
                    $params[":$field"] = $data[$field];
                }
            }
            
            if (empty($fields)) {
                Response::error('No fields to update');
                return;
            }
            
            $fields[] = "updated_at = NOW()";
            
            $sql = "UPDATE sales SET " . implode(', ', $fields) . " WHERE id = :id AND user_id = :user_id";
            $stmt = $this->conn->prepare($sql);
            $stmt->execute($params);
            
            Response::success(null, 'Sale updated successfully');
        } catch (PDOException $e) {
            error_log("Update sale error: " . $e->getMessage());
            Response::error('Failed to update sale: ' . $e->getMessage());
        }
    }
    
    public function destroy($id) {
        try {
            $userId = Auth::getUserId();
            if (!$userId) {
                Response::unauthorized('Authentication required');
                return;
            }
            
            $this->conn->beginTransaction();
            
            $getSaleSql = "SELECT * FROM sales WHERE id = :id AND user_id = :user_id";
            $getStmt = $this->conn->prepare($getSaleSql);
            $getStmt->bindParam(':id', $id);
            $getStmt->bindParam(':user_id', $userId);
            $getStmt->execute();
            $sale = $getStmt->fetch(PDO::FETCH_ASSOC);
            
            if (!$sale) {
                $this->conn->rollBack();
                Response::notFound('Sale not found');
                return;
            }
            
            $updatePurchaseSql = "UPDATE licenses SET quantity = quantity + :quantity, updated_at = NOW() WHERE id = :purchase_id";
            $updateStmt = $this->conn->prepare($updatePurchaseSql);
            $updateStmt->bindParam(':quantity', $sale['quantity']);
            $updateStmt->bindParam(':purchase_id', $sale['purchase_id']);
            $updateStmt->execute();
            
            $sql = "DELETE FROM sales WHERE id = :id AND user_id = :user_id";
            $stmt = $this->conn->prepare($sql);
            $stmt->bindParam(':id', $id);
            $stmt->bindParam(':user_id', $userId);
            $stmt->execute();
            
            $this->conn->commit();
            
            Response::success(null, 'Sale deleted successfully');
        } catch (PDOException $e) {
            if ($this->conn->inTransaction()) {
                $this->conn->rollBack();
            }
            error_log("Delete sale error: " . $e->getMessage());
            Response::error('Failed to delete sale: ' . $e->getMessage());
        }
    }
    
    public function getNextInvoiceNumber() {
        try {
            $userId = Auth::getUserId();
            if (!$userId) {
                Response::unauthorized('Authentication required');
                return;
            }
            
            $sql = "SELECT invoice_no FROM sales 
                    WHERE user_id = :user_id 
                    AND invoice_no LIKE 'CYB%' 
                    AND LENGTH(invoice_no) = 7
                    AND SUBSTRING(invoice_no, 4) REGEXP '^[0-9]+$'
                    ORDER BY CAST(SUBSTRING(invoice_no, 4) AS UNSIGNED) DESC 
                    LIMIT 1";
            $stmt = $this->conn->prepare($sql);
            $stmt->bindParam(':user_id', $userId);
            $stmt->execute();
            $lastInvoice = $stmt->fetch(PDO::FETCH_ASSOC);
            
            if ($lastInvoice && $lastInvoice['invoice_no']) {
                $lastNumber = intval(substr($lastInvoice['invoice_no'], 3));
                $nextNumber = $lastNumber + 1;
            } else {
                $nextNumber = 1;
            }
            
            $nextInvoiceNo = 'CYB' . str_pad($nextNumber, 4, '0', STR_PAD_LEFT);
            
            Response::success(['invoice_no' => $nextInvoiceNo], 'Next invoice number generated successfully');
        } catch (PDOException $e) {
            error_log("Get next invoice number error: " . $e->getMessage());
            Response::error('Failed to generate invoice number: ' . $e->getMessage());
        }
    }
    
    private function generateUUID() {
        return sprintf(
            '%04x%04x-%04x-%04x-%04x-%04x%04x%04x',
            mt_rand(0, 0xffff), mt_rand(0, 0xffff),
            mt_rand(0, 0xffff),
            mt_rand(0, 0x0fff) | 0x4000,
            mt_rand(0, 0x3fff) | 0x8000,
            mt_rand(0, 0xffff), mt_rand(0, 0xffff), mt_rand(0, 0xffff)
        );
    }
}

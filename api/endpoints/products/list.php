<?php
requireAuth();

$page = intval($_GET['page'] ?? 1);
$limit = intval($_GET['limit'] ?? 50);
$search = $_GET['search'] ?? '';
$active = $_GET['active'] ?? null;

$offset = ($page - 1) * $limit;

// Build WHERE clause
$whereConditions = [];
$params = [];

if (!empty($search)) {
    $whereConditions[] = "(title LIKE ? OR sku LIKE ? OR gtin LIKE ?)";
    $searchTerm = "%$search%";
    $params[] = $searchTerm;
    $params[] = $searchTerm;
    $params[] = $searchTerm;
}

if ($active !== null) {
    $whereConditions[] = "is_active = ?";
    $params[] = $active === 'true' ? 1 : 0;
}

$whereClause = !empty($whereConditions) ? 'WHERE ' . implode(' AND ', $whereConditions) : '';

// Get total count
$countSql = "SELECT COUNT(*) FROM products $whereClause";
$countStmt = $db->prepare($countSql);
$countStmt->execute($params);
$totalItems = $countStmt->fetchColumn();

// Get products
$sql = "
    SELECT id, wc_id, sku, gtin, title, price, cost, stock_qty, 
           tax_rate, is_active, last_synced, created_at
    FROM products 
    $whereClause
    ORDER BY title ASC
    LIMIT ? OFFSET ?
";

$params[] = $limit;
$params[] = $offset;

$stmt = $db->prepare($sql);
$stmt->execute($params);
$products = $stmt->fetchAll();

// Calculate pagination
$totalPages = ceil($totalItems / $limit);

sendResponse(true, [
    'products' => $products,
    'pagination' => [
        'current_page' => $page,
        'total_pages' => $totalPages,
        'total_items' => $totalItems,
        'per_page' => $limit
    ]
]);
?>

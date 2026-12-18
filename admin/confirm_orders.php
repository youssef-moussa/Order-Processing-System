<?php
// Lists pending publisher orders and lets the admin confirm them.
// Confirming sets status = 'Confirmed'; the trigger trg_porder_confirm
// then adds the ordered quantity to the book's stock automatically.

require_once __DIR__ . '/../config/db.php';

// Small helper so text from the database can't break the page 
function helper($text) {
    return htmlspecialchars((string)$text, ENT_QUOTES, 'UTF-8');
}

$message = '';
$isError = false;

// ---- Handle the "Confirm" button (form submitted with POST) ----
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['porder_id'])) {
    $porderId = (int)$_POST['porder_id'];
    try {
        // "AND status = 'Pending'" makes sure an order can't be confirmed twice
        $stmt = $pdo->prepare(
            "UPDATE publisher_order SET status = 'Confirmed'
             WHERE porder_id = ? AND status = 'Pending'"
        );
        $stmt->execute([$porderId]);

        if ($stmt->rowCount() > 0) {
            $message = "Order #$porderId confirmed. Stock has been updated.";
        } else {
            $message = "Order #$porderId was not found or is already confirmed.";
            $isError = true;
        }
    } catch (PDOException $e) {
        // Shows the trigger's message if the database rejects the update
        $message = "Error: " . $e->errorInfo[2];
        $isError = true;
    }
}

// ---- Load all pending orders (oldest first) ----
$orders = $pdo->query(
    "SELECT po.porder_id, po.isbn, b.title, po.quantity, po.order_date,
            b.quantity AS current_stock
     FROM publisher_order po
     JOIN book b ON b.isbn = po.isbn
     WHERE po.status = 'Pending'
     ORDER BY po.order_date"
)->fetchAll();
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Confirm Publisher Orders</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 30px; }
        table { border-collapse: collapse; width: 100%; }
        th, td { border: 1px solid #ccc; padding: 8px 12px; text-align: left; }
        th { background: #f0f0f0; }
        .msg { padding: 10px; margin-bottom: 15px; border-radius: 4px; }
        .ok  { background: #d4edda; color: #155724; }
        .err { background: #f8d7da; color: #721c24; }
        button { padding: 5px 12px; cursor: pointer; }
    </style>
</head>
<body>
    <h1>Pending Publisher Orders</h1>

    <?php if ($message !== ''): ?>
        <div class="msg <?= $isError ? 'err' : 'ok' ?>"><?= helper($message) ?></div>
    <?php endif; ?>

    <?php if (count($orders) === 0): ?>
        <p>There are no pending orders.</p>
    <?php else: ?>
        <table>
            <tr>
                <th>Order ID</th>
                <th>ISBN</th>
                <th>Title</th>
                <th>Ordered Qty</th>
                <th>Current Stock</th>
                <th>Order Date</th>
                <th>Action</th>
            </tr>
            <?php foreach ($orders as $o): ?>
                <tr>
                    <td><?= helper($o['porder_id']) ?></td>
                    <td><?= helper($o['isbn']) ?></td>
                    <td><?= helper($o['title']) ?></td>
                    <td><?= helper($o['quantity']) ?></td>
                    <td><?= helper($o['current_stock']) ?></td>
                    <td><?= helper($o['order_date']) ?></td>
                    <td>
                        <form method="post">
                            <input type="hidden" name="porder_id" value="<?= helper($o['porder_id']) ?>">
                            <button type="submit">Confirm</button>
                        </form>
                    </td>
                </tr>
            <?php endforeach; ?>
        </table>
    <?php endif; ?>
</body>
</html>
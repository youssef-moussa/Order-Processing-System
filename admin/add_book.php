<?php
// Form for the admin to add a new book (with threshold and one or more authors).
// PHP validates the input; the database constraints and the book table's
// CHECK rules are the final safety net.

require_once __DIR__ . '/../config/db.php';

function helper($text) {
    return htmlspecialchars((string)$text, ENT_QUOTES, 'UTF-8');
}

$categories = ['Science', 'Art', 'Religion', 'History', 'Geography'];
$publishers = $pdo->query("SELECT pub_id, name FROM publisher ORDER BY name")->fetchAll();
$publisherIds = array_column($publishers, 'pub_id');

$emptyForm = [
    'isbn' => '', 'title' => '', 'pub_id' => '', 'year' => '', 'price' => '',
    'category' => '', 'quantity' => '0', 'threshold' => '', 'authors' => '',
];
$f = $emptyForm;
$errors = [];
$success = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // Read every field (trim removes spaces at the start and end)
    foreach ($f as $key => $value) {
        $f[$key] = trim($_POST[$key] ?? '');
    }

    // ---- Validation ----
    if ($f['isbn'] === '' || strlen($f['isbn']) > 17) {
        $errors[] = 'ISBN is required (maximum 17 characters).';
    }
    if ($f['title'] === '' || strlen($f['title']) > 200) {
        $errors[] = 'Title is required (maximum 200 characters).';
    }
    if (!ctype_digit($f['pub_id']) || !in_array((int)$f['pub_id'], array_map('intval', $publisherIds), true)) {
        $errors[] = 'Please choose a valid publisher.';
    }
    $maxYear = (int)date('Y') + 1;
    if (!ctype_digit($f['year']) || (int)$f['year'] < 1901 || (int)$f['year'] > $maxYear) {
        $errors[] = "Publication year must be between 1901 and $maxYear.";
    }
    if (!is_numeric($f['price']) || (float)$f['price'] <= 0) {
        $errors[] = 'Price must be a number greater than 0.';
    }
    if (!in_array($f['category'], $categories, true)) {
        $errors[] = 'Please choose a valid category.';
    }
    if (!ctype_digit($f['quantity'])) {
        $errors[] = 'Quantity in stock must be 0 or more.';
    }
    if (!ctype_digit($f['threshold'])) {
        $errors[] = 'Threshold must be 0 or more.';
    }

    // Authors are typed separated by commas: "Stephen Hawking, Leonard Mlodinow"
    $authorNames = [];
    $seen = [];
    foreach (explode(',', $f['authors']) as $name) {
        $name = trim($name);
        if ($name === '') continue;
        $key = mb_strtolower($name);
        if (isset($seen[$key])) continue;          // skip repeated names
        $seen[$key] = true;
        if (mb_strlen($name) > 50) {
            $errors[] = "Author name is too long: $name";
        }
        $authorNames[] = $name;
    }
    if (count($authorNames) === 0) {
        $errors[] = 'Enter at least one author (separate several authors with commas).';
    }

    // ---- Save everything in one transaction (all or nothing) ----
    if (count($errors) === 0) {
        try {
            $pdo->beginTransaction();

            $stmt = $pdo->prepare(
                "INSERT INTO book (isbn, title, pub_id, publication_year, selling_price, category, quantity, threshold)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?)"
            );
            $stmt->execute([
                $f['isbn'], $f['title'], (int)$f['pub_id'], (int)$f['year'],
                $f['price'], $f['category'], (int)$f['quantity'], (int)$f['threshold'],
            ]);

            $findAuthor   = $pdo->prepare("SELECT author_id FROM author WHERE name = ?");
            $insertAuthor = $pdo->prepare("INSERT INTO author (name) VALUES (?)");
            $linkAuthor   = $pdo->prepare("INSERT INTO book_author (isbn, author_id) VALUES (?, ?)");

            foreach ($authorNames as $name) {
                $findAuthor->execute([$name]);
                $authorId = $findAuthor->fetchColumn();
                if ($authorId === false) {                 // new author: create it
                    $insertAuthor->execute([$name]);
                    $authorId = $pdo->lastInsertId();
                }
                $linkAuthor->execute([$f['isbn'], $authorId]);
            }

            $pdo->commit();
            $success = 'Book "' . $f['title'] . '" was added successfully.';
            $f = $emptyForm;                               // clear the form
        } catch (PDOException $e) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }
            if ($e->errorInfo[1] == 1062) {                // duplicate key
                $errors[] = 'A book with this ISBN already exists.';
            } else {
                $errors[] = 'Database error: ' . $e->errorInfo[2];
            }
        }
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Add New Book</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 30px; max-width: 600px; }
        label { display: block; margin-top: 12px; font-weight: bold; }
        input, select { width: 100%; padding: 7px; box-sizing: border-box; }
        .hint { font-weight: normal; color: #666; font-size: 0.9em; }
        .msg { padding: 10px; margin-bottom: 15px; border-radius: 4px; }
        .ok  { background: #d4edda; color: #155724; }
        .err { background: #f8d7da; color: #721c24; }
        button { margin-top: 20px; padding: 8px 20px; cursor: pointer; }
    </style>
</head>
<body>
    <h1>Add New Book</h1>

    <?php if ($success !== ''): ?>
        <div class="msg ok"><?= helper($success) ?></div>
    <?php endif; ?>

    <?php if (count($errors) > 0): ?>
        <div class="msg err">
            <?php foreach ($errors as $err): ?>
                <div><?= helper($err) ?></div>
            <?php endforeach; ?>
        </div>
    <?php endif; ?>

    <form method="post">
        <label>ISBN</label>
        <input type="text" name="isbn" maxlength="17" value="<?= helper($f['isbn']) ?>" required>

        <label>Title</label>
        <input type="text" name="title" maxlength="200" value="<?= helper($f['title']) ?>" required>

        <label>Authors <span class="hint">(separate several authors with commas)</span></label>
        <input type="text" name="authors" value="<?= helper($f['authors']) ?>" required>

        <label>Publisher</label>
        <select name="pub_id" required>
            <option value="">-- choose a publisher --</option>
            <?php foreach ($publishers as $p): ?>
                <option value="<?= helper($p['pub_id']) ?>" <?= ((string)$p['pub_id'] === $f['pub_id']) ? 'selected' : '' ?>>
                    <?= helper($p['name']) ?>
                </option>
            <?php endforeach; ?>
        </select>

        <label>Publication Year</label>
        <input type="number" name="year" min="1901" value="<?= helper($f['year']) ?>" required>

        <label>Selling Price</label>
        <input type="number" name="price" min="0.01" step="0.01" value="<?= helper($f['price']) ?>" required>

        <label>Category</label>
        <select name="category" required>
            <option value="">-- choose a category --</option>
            <?php foreach ($categories as $c): ?>
                <option value="<?= helper($c) ?>" <?= ($c === $f['category']) ? 'selected' : '' ?>><?= helper($c) ?></option>
            <?php endforeach; ?>
        </select>

        <label>Quantity in Stock</label>
        <input type="number" name="quantity" min="0" value="<?= helper($f['quantity']) ?>" required>

        <label>Threshold <span class="hint">(minimum stock to maintain)</span></label>
        <input type="number" name="threshold" min="0" value="<?= helper($f['threshold']) ?>" required>

        <button type="submit">Add Book</button>
    </form>
</body>
</html>
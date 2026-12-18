const router = require('express').Router();
const db = require('../db');
const auth = require('../middleware/auth');

router.use(auth);

async function getCartId(customerId) {
  const [rows] = await db.query('SELECT cart_id FROM cart WHERE customer_id = ?', [customerId]);
  if (rows.length) return rows[0].cart_id;
  const [r] = await db.query('INSERT INTO cart (customer_id) VALUES (?)', [customerId]);
  return r.insertId;
}

router.get('/', async (req, res) => {
  const cartId = await getCartId(req.user.customer_id);
  const [items] = await db.query(
    `SELECT ci.isbn, b.title, b.selling_price AS unit_price, ci.quantity,
            b.quantity AS stock, ci.quantity * b.selling_price AS line_total
     FROM cart_item ci
     JOIN book b ON b.isbn = ci.isbn
     WHERE ci.cart_id = ?`,
    [cartId]
  );
  const total = items.reduce((s, i) => s + Number(i.line_total), 0);
  res.json({ items, total: Number(total.toFixed(2)) });
});

router.post('/add', async (req, res) => {
  const isbn = req.body.isbn;
  const qty = parseInt(req.body.quantity ?? 1, 10);
  if (!isbn || !Number.isInteger(qty) || qty < 1)
    return res.status(400).json({ error: 'Invalid isbn or quantity' });

  const [books] = await db.query('SELECT quantity FROM book WHERE isbn = ?', [isbn]);
  if (!books.length) return res.status(404).json({ error: 'Book not found' });

  const cartId = await getCartId(req.user.customer_id);
  const [existing] = await db.query(
    'SELECT quantity FROM cart_item WHERE cart_id = ? AND isbn = ?', [cartId, isbn]
  );
  const inCart = existing.length ? existing[0].quantity : 0;
  if (inCart + qty > books[0].quantity)
    return res.status(400).json({ error: `Only ${books[0].quantity} in stock` });

  await db.query(
    `INSERT INTO cart_item (cart_id, isbn, quantity) VALUES (?, ?, ?)
     ON DUPLICATE KEY UPDATE quantity = quantity + ?`,
    [cartId, isbn, qty, qty]
  );
  res.status(201).json({ message: 'Added to cart' });
});

router.delete('/:isbn', async (req, res) => {
  const cartId = await getCartId(req.user.customer_id);
  const [r] = await db.query(
    'DELETE FROM cart_item WHERE cart_id = ? AND isbn = ?', [cartId, req.params.isbn]
  );
  if (!r.affectedRows) return res.status(404).json({ error: 'Item not in cart' });
  res.json({ message: 'Removed' });
});

module.exports = router;
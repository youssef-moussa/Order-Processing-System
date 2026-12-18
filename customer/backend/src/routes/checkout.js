const router = require('express').Router();
const db = require('../db');
const auth = require('../middleware/auth');

router.use(auth);

function validCard(number, expiry) {
  const digits = String(number || '').replace(/[\s-]/g, '');
  if (!/^\d{16}$/.test(digits)) return 'Card number must be 16 digits';
  const m = /^(\d{1,2})\/(\d{2}|\d{4})$/.exec(String(expiry || '').trim());
  if (!m) return 'Expiry must be MM/YY';
  const month = parseInt(m[1], 10);
  let year = parseInt(m[2], 10);
  if (year < 100) year += 2000;
  if (month < 1 || month > 12) return 'Invalid expiry month';
  const endOfMonth = new Date(year, month, 0, 23, 59, 59);
  if (endOfMonth < new Date()) return 'Card has expired';
  return null;
}

router.post('/', async (req, res) => {
  const err = validCard(req.body.card_number, req.body.expiry);
  if (err) return res.status(400).json({ error: err });

  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();

    const [items] = await conn.query(
      `SELECT ci.isbn, ci.quantity, b.selling_price, b.quantity AS stock, b.title
       FROM cart c
       JOIN cart_item ci ON ci.cart_id = c.cart_id
       JOIN book b ON b.isbn = ci.isbn
       WHERE c.customer_id = ?
       ORDER BY ci.isbn
       FOR UPDATE`,
      [req.user.customer_id]
    );
    if (!items.length) {
      await conn.rollback();
      return res.status(400).json({ error: 'Cart is empty' });
    }

    for (const i of items) {
      if (i.quantity > i.stock) {
        await conn.rollback();
        return res.status(400).json({ error: `Not enough stock for "${i.title}" (only ${i.stock} left)` });
      }
    }

    const [so] = await conn.query(
      'INSERT INTO sale_order (customer_id, total_price) VALUES (?, 0)',
      [req.user.customer_id]
    );
    const saleId = so.insertId;

    let total = 0;
    for (const i of items) {
      await conn.query(
        'INSERT INTO sale_order_item (sale_id, isbn, quantity, unit_price) VALUES (?, ?, ?, ?)',
        [saleId, i.isbn, i.quantity, i.selling_price]
      );
      await conn.query(
        'UPDATE book SET quantity = quantity - ? WHERE isbn = ?',
        [i.quantity, i.isbn]
      );
      total += i.quantity * Number(i.selling_price);
    }
    total = Number(total.toFixed(2));

    await conn.query('UPDATE sale_order SET total_price = ? WHERE sale_id = ?', [total, saleId]);
    await conn.query(
      `DELETE ci FROM cart_item ci
       JOIN cart c ON c.cart_id = ci.cart_id
       WHERE c.customer_id = ?`,
      [req.user.customer_id]
    );

    await conn.commit();
    res.status(201).json({ sale_id: saleId, total_price: total });
  } catch (e) {
    await conn.rollback();
    if (e.sqlState === '45000') return res.status(400).json({ error: e.message });
    res.status(500).json({ error: 'Checkout failed' });
  } finally {
    conn.release();
  }
});

module.exports = router;
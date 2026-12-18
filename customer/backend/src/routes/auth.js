const router = require('express').Router();
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../db');
const auth = require('../middleware/auth');

router.post('/signup', async (req, res) => {
  const { username, password, first_name, last_name, email, phone_number, shipping_address } = req.body;
  if (!username || !password || !first_name || !last_name || !email || !phone_number || !shipping_address)
    return res.status(400).json({ error: 'All fields are required' });
  if (password.length < 6)
    return res.status(400).json({ error: 'Password must be at least 6 characters' });

  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();
    const hash = await bcrypt.hash(password, 10);
    const [r] = await conn.query(
      `INSERT INTO customer (username, password_hashed, first_name, last_name, email, phone_number, shipping_address)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [username, hash, first_name, last_name, email, phone_number, shipping_address]
    );
    await conn.query('INSERT INTO cart (customer_id) VALUES (?)', [r.insertId]);
    await conn.commit();
    res.status(201).json({ customer_id: r.insertId });
  } catch (e) {
    await conn.rollback();
    if (e.code === 'ER_DUP_ENTRY')
      return res.status(409).json({ error: 'Username or email already exists' });
    res.status(500).json({ error: 'Signup failed' });
  } finally {
    conn.release();
  }
});

router.post('/login', async (req, res) => {
  const { username, password } = req.body;
  const [rows] = await db.query('SELECT * FROM customer WHERE username = ?', [username]);
  if (!rows.length) return res.status(401).json({ error: 'Wrong username or password' });
  const ok = await bcrypt.compare(password, rows[0].password_hashed);
  if (!ok) return res.status(401).json({ error: 'Wrong username or password' });
  const token = jwt.sign({ customer_id: rows[0].customer_id }, process.env.JWT_SECRET, { expiresIn: '4h' });
  res.json({ token, first_name: rows[0].first_name });
});

router.post('/logout', auth, async (req, res) => {
  await db.query(
    `DELETE ci FROM cart_item ci
     JOIN cart c ON c.cart_id = ci.cart_id
     WHERE c.customer_id = ?`,
    [req.user.customer_id]
  );
  res.json({ message: 'Logged out' });
});

module.exports = router;
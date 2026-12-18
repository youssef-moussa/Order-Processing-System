const router = require('express').Router();
const bcrypt = require('bcryptjs');
const db = require('../db');
const auth = require('../middleware/auth');

router.use(auth);

router.get('/', async (req, res) => {
  const [rows] = await db.query(
    `SELECT customer_id, username, first_name, last_name, email, phone_number, shipping_address
     FROM customer WHERE customer_id = ?`,
    [req.user.customer_id]
  );
  res.json(rows[0]);
});

router.put('/', async (req, res) => {
  const { first_name, last_name, email, phone_number, shipping_address, password } = req.body;
  try {
    if (password) {
      if (password.length < 6) return res.status(400).json({ error: 'Password must be at least 6 characters' });
      const hash = await bcrypt.hash(password, 10);
      await db.query('UPDATE customer SET password_hashed = ? WHERE customer_id = ?', [hash, req.user.customer_id]);
    }
    await db.query(
      `UPDATE customer SET first_name = ?, last_name = ?, email = ?, phone_number = ?, shipping_address = ?
       WHERE customer_id = ?`,
      [first_name, last_name, email, phone_number, shipping_address, req.user.customer_id]
    );
    res.json({ message: 'Profile updated' });
  } catch (e) {
    if (e.code === 'ER_DUP_ENTRY') return res.status(409).json({ error: 'Email already exists' });
    res.status(500).json({ error: 'Update failed' });
  }
});

module.exports = router;
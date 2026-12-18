const router = require('express').Router();
const db = require('../db');
const auth = require('../middleware/auth');

router.use(auth);

router.get('/', async (req, res) => {
  const { isbn, title, category, author, publisher } = req.query;
  const where = [];
  const params = [];

  if (isbn) { where.push('b.isbn LIKE ?'); params.push(`%${isbn}%`); }
  if (title) { where.push('b.title LIKE ?'); params.push(`%${title}%`); }
  if (category) { where.push('b.category = ?'); params.push(category); }
  if (publisher) { where.push('p.name LIKE ?'); params.push(`%${publisher}%`); }
  if (author) {
    where.push(`b.isbn IN (
      SELECT ba2.isbn FROM book_author ba2
      JOIN author a2 ON a2.author_id = ba2.author_id
      WHERE a2.name LIKE ?)`);
    params.push(`%${author}%`);
  }

  const sql = `
    SELECT b.isbn, b.title, b.publication_year, b.selling_price, b.category, b.quantity,
           p.name AS publisher,
           GROUP_CONCAT(a.name SEPARATOR ', ') AS authors,
           IF(b.quantity > 0, 'Available', 'Out of stock') AS availability
    FROM book b
    JOIN publisher p ON p.pub_id = b.pub_id
    LEFT JOIN book_author ba ON ba.isbn = b.isbn
    LEFT JOIN author a ON a.author_id = ba.author_id
    ${where.length ? 'WHERE ' + where.join(' AND ') : ''}
    GROUP BY b.isbn, p.name
    ORDER BY b.title`;

  const [rows] = await db.query(sql, params);
  res.json(rows);
});

module.exports = router;
const router = require('express').Router();
const db = require('../db');
const auth = require('../middleware/auth');

router.use(auth);

router.get('/', async (req, res) => {
  const [rows] = await db.query(
    `SELECT so.sale_id, so.order_date, so.total_price,
            soi.isbn, b.title, soi.quantity, soi.unit_price,
            soi.quantity * soi.unit_price AS line_total
     FROM sale_order so
     JOIN sale_order_item soi ON soi.sale_id = so.sale_id
     JOIN book b ON b.isbn = soi.isbn
     WHERE so.customer_id = ?
     ORDER BY so.order_date DESC, so.sale_id DESC, b.title`,
    [req.user.customer_id]
  );

  const map = new Map();
  for (const r of rows) {
    if (!map.has(r.sale_id)) {
      map.set(r.sale_id, {
        sale_id: r.sale_id,
        order_date: r.order_date,
        total_price: r.total_price,
        items: []
      });
    }
    map.get(r.sale_id).items.push({
      isbn: r.isbn,
      title: r.title,
      quantity: r.quantity,
      unit_price: r.unit_price,
      line_total: r.line_total
    });
  }
  res.json([...map.values()]);
});

module.exports = router;
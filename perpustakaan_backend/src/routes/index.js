const express = require('express');
const router = express.Router();
const { register, login, getProfile } = require('../controllers/authController');
const { getAllBooks, getBookById, getGenres, createBook, updateBook, deleteBook } = require('../controllers/bookController');
const { getAllMembers, getMemberById, getMyLoans, getAllLoans, createLoan, returnBook, getDashboardStats } = require('../controllers/libraryController');
const { authenticateToken, requireAdmin } = require('../middleware/auth');

// Auth
router.post('/auth/register', register);
router.post('/auth/login', login);
router.get('/auth/profile', authenticateToken, getProfile);

// Books (public read, admin write)
router.get('/books', authenticateToken, getAllBooks);
router.get('/books/genres', authenticateToken, getGenres);
router.get('/books/:id', authenticateToken, getBookById);
router.post('/books', authenticateToken, createBook);
router.put('/books/:id', authenticateToken, updateBook);
router.delete('/books/:id', authenticateToken, deleteBook);

// Members (admin only)
router.get('/members', authenticateToken, requireAdmin, getAllMembers);
router.get('/members/:id', authenticateToken, requireAdmin, getMemberById);

// Loans
router.get('/loans', authenticateToken, requireAdmin, getAllLoans);
router.post('/loans', authenticateToken, requireAdmin, createLoan);
router.put('/loans/:id/return', authenticateToken, requireAdmin, returnBook);
router.get('/my-loans', authenticateToken, getMyLoans);

// Dashboard
router.get('/dashboard', authenticateToken, getDashboardStats);

// Member bisa pinjam sendiri
router.post('/my-loans', authenticateToken, async (req, res) => {
  const { get, run } = require('../config/database');
  try {
    const { book_id } = req.body;
    if (!book_id) return res.status(400).json({ success: false, message: 'book_id wajib diisi.' });

    const member = await get('SELECT * FROM members WHERE user_id = ?', [req.user.id]);
    if (!member) return res.status(404).json({ success: false, message: 'Data member tidak ditemukan.' });

    const book = await get('SELECT * FROM books WHERE id = ?', [book_id]);
    if (!book) return res.status(404).json({ success: false, message: 'Buku tidak ditemukan.' });
    if (book.stock <= 0) return res.status(400).json({ success: false, message: 'Stok buku habis.' });

    const existing = await get('SELECT * FROM loans WHERE member_id = ? AND book_id = ? AND return_date IS NULL', [member.id, book_id]);
    if (existing) return res.status(400).json({ success: false, message: 'Kamu sudah meminjam buku ini.' });

    const dueDate = new Date();
    dueDate.setDate(dueDate.getDate() + 14);
    const dueDateStr = dueDate.toISOString().split('T')[0];

    const result = await run('INSERT INTO loans (member_id, book_id, due_date, status) VALUES (?, ?, ?, ?)', [member.id, book_id, dueDateStr, 'borrowed']);
    await run('UPDATE books SET stock = stock - 1 WHERE id = ?', [book_id]);

    res.status(201).json({ success: true, message: 'Buku berhasil dipinjam!', data: { loan_id: result.lastID, due_date: dueDateStr } });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// Member bisa batalkan pinjaman sendiri
router.delete('/my-loans/:id', authenticateToken, async (req, res) => {
  const { get, run } = require('../config/database');
  try {
    const member = await get('SELECT * FROM members WHERE user_id = ?', [req.user.id]);
    const loan = await get('SELECT * FROM loans WHERE id = ? AND member_id = ?', [req.params.id, member.id]);
    if (!loan) return res.status(404).json({ success: false, message: 'Pinjaman tidak ditemukan.' });
    if (loan.return_date) return res.status(400).json({ success: false, message: 'Buku sudah dikembalikan.' });

    await run('DELETE FROM loans WHERE id = ?', [req.params.id]);
    await run('UPDATE books SET stock = stock + 1 WHERE id = ?', [loan.book_id]);

    res.json({ success: true, message: 'Pinjaman berhasil dibatalkan.' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

module.exports = router;
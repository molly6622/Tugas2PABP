const { get, all, run } = require('../config/database');

const getAllMembers = async (req, res) => {
  try {
    const { search, status } = req.query;
    let where = 'WHERE 1=1';
    const params = [];
    if (search) {
      where += ' AND (u.name LIKE ? OR m.member_code LIKE ? OR u.email LIKE ?)';
      const s = `%${search}%`; params.push(s, s, s);
    }
    if (status) { where += ' AND m.status = ?'; params.push(status); }
    const members = await all(`SELECT m.*,u.name,u.email FROM members m JOIN users u ON m.user_id=u.id ${where} ORDER BY m.joined_at DESC`, params);
    res.json({ success: true, data: members });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
};

const getMemberById = async (req, res) => {
  try {
    const member = await get('SELECT m.*,u.name,u.email FROM members m JOIN users u ON m.user_id=u.id WHERE m.id=?', [req.params.id]);
    if (!member) return res.status(404).json({ success: false, message: 'Anggota tidak ditemukan.' });
    const loans = await all('SELECT l.*,b.title,b.author,b.genre FROM loans l JOIN books b ON l.book_id=b.id WHERE l.member_id=? ORDER BY l.loan_date DESC', [req.params.id]);
    res.json({ success: true, data: { ...member, loans } });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
};

const getMyLoans = async (req, res) => {
  try {
    const member = await get('SELECT * FROM members WHERE user_id = ?', [req.user.id]);
    if (!member) return res.status(404).json({ success: false, message: 'Data anggota tidak ditemukan.' });
    const loans = await all('SELECT l.*,b.title,b.author,b.genre,b.isbn FROM loans l JOIN books b ON l.book_id=b.id WHERE l.member_id=? ORDER BY l.loan_date DESC', [member.id]);
    res.json({ success: true, data: loans });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
};

const getAllLoans = async (req, res) => {
  try {
    const { status } = req.query;
    let where = 'WHERE 1=1';
    const params = [];
    if (status) { where += ' AND l.status = ?'; params.push(status); }
    const loans = await all(`SELECT l.*,b.title as book_title,b.author,m.member_code,u.name as member_name FROM loans l JOIN books b ON l.book_id=b.id JOIN members m ON l.member_id=m.id JOIN users u ON m.user_id=u.id ${where} ORDER BY l.loan_date DESC`, params);
    res.json({ success: true, data: loans });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
};

const createLoan = async (req, res) => {
  try {
    const { member_id, book_id, due_date } = req.body;
    if (!member_id || !book_id || !due_date)
      return res.status(400).json({ success: false, message: 'member_id, book_id, dan due_date wajib diisi.' });
    const book = await get('SELECT * FROM books WHERE id = ?', [book_id]);
    if (!book) return res.status(404).json({ success: false, message: 'Buku tidak ditemukan.' });
    if (book.stock <= 0) return res.status(400).json({ success: false, message: 'Stok buku habis.' });
    const result = await run('INSERT INTO loans (member_id,book_id,due_date) VALUES (?,?,?)', [member_id, book_id, due_date]);
    await run('UPDATE books SET stock = stock - 1 WHERE id = ?', [book_id]);
    const loan = await get('SELECT * FROM loans WHERE id = ?', [result.lastID]);
    res.status(201).json({ success: true, message: 'Peminjaman berhasil.', data: loan });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
};

const returnBook = async (req, res) => {
  try {
    const loan = await get('SELECT * FROM loans WHERE id = ?', [req.params.id]);
    if (!loan) return res.status(404).json({ success: false, message: 'Data peminjaman tidak ditemukan.' });
    if (loan.return_date) return res.status(400).json({ success: false, message: 'Buku sudah dikembalikan.' });
    const today = new Date().toISOString().split('T')[0];
    await run('UPDATE loans SET return_date=?,status=? WHERE id=?', [today, 'returned', req.params.id]);
    await run('UPDATE books SET stock = stock + 1 WHERE id = ?', [loan.book_id]);
    res.json({ success: true, message: 'Pengembalian buku berhasil.' });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
};

const getDashboardStats = async (req, res) => {
  try {
    const totalBooks = (await get('SELECT COUNT(*) as c FROM books')).c;
    const totalMembers = (await get('SELECT COUNT(*) as c FROM members')).c;
    const activeLoan = (await get("SELECT COUNT(*) as c FROM loans WHERE status='borrowed'")).c;
    const overdue = (await get("SELECT COUNT(*) as c FROM loans WHERE status='overdue' OR (status='borrowed' AND due_date < date('now'))")).c;
    const recentLoans = await all(`SELECT l.*,b.title,u.name as member_name FROM loans l JOIN books b ON l.book_id=b.id JOIN members m ON l.member_id=m.id JOIN users u ON m.user_id=u.id ORDER BY l.loan_date DESC LIMIT 5`);
    res.json({ success: true, data: { total_books: totalBooks, total_members: totalMembers, active_loans: activeLoan, overdue_loans: overdue, recent_loans: recentLoans } });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
};

module.exports = { getAllMembers, getMemberById, getMyLoans, getAllLoans, createLoan, returnBook, getDashboardStats };
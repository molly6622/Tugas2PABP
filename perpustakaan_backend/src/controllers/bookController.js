const { get, all, run } = require('../config/database');

const getAllBooks = async (req, res) => {
  try {
    const { search, genre, page = 1, limit = 20 } = req.query;
    const offset = (page - 1) * limit;
    let where = 'WHERE 1=1';
    const params = [];
    if (search) {
      where += ' AND (title LIKE ? OR author LIKE ? OR isbn LIKE ?)';
      const s = `%${search}%`;
      params.push(s, s, s);
    }
    if (genre && genre !== 'Semua') { where += ' AND genre = ?'; params.push(genre); }
    const total = (await get(`SELECT COUNT(*) as c FROM books ${where}`, params)).c;
    const books = await all(`SELECT * FROM books ${where} ORDER BY created_at DESC LIMIT ? OFFSET ?`, [...params, parseInt(limit), parseInt(offset)]);
    res.json({ success: true, data: books, pagination: { total, page: parseInt(page), limit: parseInt(limit), total_pages: Math.ceil(total / limit) } });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
};

const getBookById = async (req, res) => {
  try {
    const book = await get('SELECT * FROM books WHERE id = ?', [req.params.id]);
    if (!book) return res.status(404).json({ success: false, message: 'Buku tidak ditemukan.' });
    res.json({ success: true, data: book });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
};

const getGenres = async (req, res) => {
  try {
    const rows = await all('SELECT DISTINCT genre FROM books WHERE genre IS NOT NULL ORDER BY genre');
    res.json({ success: true, data: rows.map(r => r.genre) });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
};

const createBook = async (req, res) => {
  try {
    const { title, author, isbn, genre, publisher, year, stock, description } = req.body;
    if (!title || !author) return res.status(400).json({ success: false, message: 'Judul dan penulis wajib diisi.' });
    const result = await run(
      'INSERT INTO books (title,author,isbn,genre,publisher,year,stock,description,added_by) VALUES (?,?,?,?,?,?,?,?,?)',
      [title, author, isbn, genre, publisher, year, stock || 1, description, req.user.id]
    );
    const book = await get('SELECT * FROM books WHERE id = ?', [result.lastID]);
    res.status(201).json({ success: true, message: 'Buku berhasil ditambahkan.', data: book });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
};

const updateBook = async (req, res) => {
  try {
    const book = await get('SELECT * FROM books WHERE id = ?', [req.params.id]);
    if (!book) return res.status(404).json({ success: false, message: 'Buku tidak ditemukan.' });
    
    // Cek apakah user yang edit adalah yang menambahkan buku
    if (book.added_by && book.added_by !== req.user.id && req.user.role !== 'admin') {
      return res.status(403).json({ success: false, message: 'Kamu hanya bisa mengedit buku yang kamu tambahkan.' });
    }

    const { title, author, isbn, genre, publisher, year, stock, description } = req.body;
    await run('UPDATE books SET title=?,author=?,isbn=?,genre=?,publisher=?,year=?,stock=?,description=? WHERE id=?',
      [title || book.title, author || book.author, isbn || book.isbn, genre || book.genre,
       publisher || book.publisher, year || book.year, stock ?? book.stock, description || book.description, req.params.id]);
    const updated = await get('SELECT * FROM books WHERE id = ?', [req.params.id]);
    res.json({ success: true, message: 'Buku berhasil diperbarui.', data: updated });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
};

const deleteBook = async (req, res) => {
  try {
    const book = await get('SELECT * FROM books WHERE id = ?', [req.params.id]);
    if (!book) return res.status(404).json({ success: false, message: 'Buku tidak ditemukan.' });

    // Cek apakah user yang hapus adalah yang menambahkan buku
    if (book.added_by && book.added_by !== req.user.id && req.user.role !== 'admin') {
      return res.status(403).json({ success: false, message: 'Kamu hanya bisa menghapus buku yang kamu tambahkan.' });
    }

    await run('DELETE FROM books WHERE id = ?', [req.params.id]);
    res.json({ success: true, message: 'Buku berhasil dihapus.' });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
};

module.exports = { getAllBooks, getBookById, getGenres, createBook, updateBook, deleteBook };
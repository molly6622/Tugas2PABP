const sqlite3 = require('sqlite3').verbose();
const path = require('path');

const DB_PATH = path.join(__dirname, '../../perpustakaan.db');
const db = new sqlite3.Database(DB_PATH);

// Helper: jalankan query yang tidak return data (INSERT, UPDATE, DELETE, CREATE)
const run = (sql, params = []) => new Promise((resolve, reject) => {
  db.run(sql, params, function (err) {
    if (err) reject(err);
    else resolve({ lastID: this.lastID, changes: this.changes });
  });
});

// Helper: ambil satu baris
const get = (sql, params = []) => new Promise((resolve, reject) => {
  db.get(sql, params, (err, row) => {
    if (err) reject(err);
    else resolve(row);
  });
});

// Helper: ambil banyak baris
const all = (sql, params = []) => new Promise((resolve, reject) => {
  db.all(sql, params, (err, rows) => {
    if (err) reject(err);
    else resolve(rows);
  });
});

async function initDB() {
  await run(`CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    password TEXT NOT NULL,
    role TEXT DEFAULT 'member',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
  )`);

  await run(`CREATE TABLE IF NOT EXISTS books (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    author TEXT NOT NULL,
    isbn TEXT UNIQUE,
    genre TEXT,
    publisher TEXT,
    year INTEGER,
    stock INTEGER DEFAULT 1,
    cover_url TEXT,
    description TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
  )`);

  await run(`CREATE TABLE IF NOT EXISTS members (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER UNIQUE,
    member_code TEXT UNIQUE NOT NULL,
    address TEXT,
    phone TEXT,
    status TEXT DEFAULT 'active',
    joined_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
  )`);

  await run(`CREATE TABLE IF NOT EXISTS loans (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    member_id INTEGER NOT NULL,
    book_id INTEGER NOT NULL,
    loan_date DATE DEFAULT CURRENT_DATE,
    due_date DATE NOT NULL,
    return_date DATE,
    status TEXT DEFAULT 'borrowed',
    FOREIGN KEY (member_id) REFERENCES books(id),
    FOREIGN KEY (book_id) REFERENCES books(id)
  )`);

  // Seed data
  const bookCount = await get('SELECT COUNT(*) as c FROM books');
  if (bookCount.c === 0) {
    const bcrypt = require('bcryptjs');
    const hash = bcrypt.hashSync('password123', 10);
    const adminHash = bcrypt.hashSync('admin123', 10);

    const books = [
      ['Laskar Pelangi', 'Andrea Hirata', '978-979-1231-00-1', 'Novel', 'Bentang Pustaka', 2005, 5, 'Kisah persahabatan anak-anak di Belitung yang penuh semangat dan impian besar dalam keterbatasan.'],
      ['Bumi Manusia', 'Pramoedya Ananta Toer', '978-979-408-519-2', 'Sastra', 'Lentera Dipantara', 1980, 3, 'Kisah cinta dan perjuangan Minke di era kolonial Belanda yang sarat kritik sosial dan politik.'],
      ['Negeri 5 Menara', 'Ahmad Fuadi', '978-602-03-0834-5', 'Novel', 'Gramedia', 2009, 4, 'Kisah enam santri pesantren yang bermimpi menatap dunia lewat semangat man jadda wajada.'],
      ['Perahu Kertas', 'Dee Lestari', '978-979-22-4947-4', 'Romansa', 'Bentang', 2009, 6, 'Roman tentang Kugy dan Keenan yang bertemu di Bandung dan menemukan dunia masing-masing.'],
      ['Pulang', 'Tere Liye', '978-602-291-066-4', 'Thriller', 'Republika', 2015, 5, 'Kisah seorang pemuda yang terlibat dunia gelap dan pencarian jati dirinya yang sesungguhnya.'],
      ['Harry Potter dan Batu Bertuah', 'J.K. Rowling', '978-602-06-0511-0', 'Fantasi', 'Gramedia', 2000, 8, 'Petualangan Harry Potter di Hogwarts, sekolah sihir yang mengubah hidupnya selamanya.'],
      ['The Alchemist', 'Paulo Coelho', '978-979-22-7531-2', 'Filosofi', 'Gramedia', 1988, 4, 'Perjalanan Santiago sang pengembara dalam mengejar impiannya menemukan harta karun.'],
      ['Dilan 1990', 'Pidi Baiq', '978-602-7968-48-2', 'Romansa', 'Pastel Books', 2014, 7, 'Kisah cinta remaja SMA di Bandung tahun 1990 yang manis dan membekas.'],
      ['Atomic Habits', 'James Clear', '978-602-06-2776-1', 'Self-Help', 'Gramedia', 2018, 3, 'Panduan praktis membangun kebiasaan baik dan menghilangkan kebiasaan buruk secara efektif.'],
      ['Sapiens', 'Yuval Noah Harari', '978-602-06-0905-7', 'Non-Fiksi', 'KPG', 2011, 2, 'Sejarah singkat umat manusia dari zaman batu hingga revolusi ilmu pengetahuan modern.'],
      ['Filosofi Teras', 'Henry Manampiring', '978-602-03-8613-8', 'Filosofi', 'Kompas', 2018, 5, 'Panduan hidup Stoisisme ala Indonesia untuk menghadapi dunia yang penuh tekanan.'],
      ['Ronggeng Dukuh Paruk', 'Ahmad Tohari', '978-979-22-5519-2', 'Sastra', 'Gramedia', 1982, 3, 'Kisah tragis Srintil sang ronggeng dan Rasus di desa Paruk yang terjerat sejarah kelam.'],
    ];

    for (const b of books) {
      await run('INSERT OR IGNORE INTO books (title,author,isbn,genre,publisher,year,stock,description) VALUES (?,?,?,?,?,?,?,?)', b);
    }

    await run('INSERT OR IGNORE INTO users (name,email,password,role) VALUES (?,?,?,?)', ['Admin Perpustakaan', 'admin@perpus.com', adminHash, 'admin']);
    await run('INSERT OR IGNORE INTO users (name,email,password,role) VALUES (?,?,?,?)', ['Budi Santoso', 'budi@email.com', hash, 'member']);
    await run('INSERT OR IGNORE INTO users (name,email,password,role) VALUES (?,?,?,?)', ['Siti Rahayu', 'siti@email.com', hash, 'member']);

    const budi = await get('SELECT id FROM users WHERE email = ?', ['budi@email.com']);
    const siti = await get('SELECT id FROM users WHERE email = ?', ['siti@email.com']);
    const admin = await get('SELECT id FROM users WHERE email = ?', ['admin@perpus.com']);

    await run('INSERT OR IGNORE INTO members (user_id,member_code,address,phone) VALUES (?,?,?,?)', [admin.id, 'MBR-000', 'Jl. Admin No. 1', '081111111111']);
    await run('INSERT OR IGNORE INTO members (user_id,member_code,address,phone) VALUES (?,?,?,?)', [budi.id, 'MBR-001', 'Jl. Merdeka No. 10', '081234567890']);
    await run('INSERT OR IGNORE INTO members (user_id,member_code,address,phone) VALUES (?,?,?,?)', [siti.id, 'MBR-002', 'Jl. Sudirman No. 5', '089876543210']);

    const budiMember = await get('SELECT id FROM members WHERE member_code = ?', ['MBR-001']);
    const sitiMember = await get('SELECT id FROM members WHERE member_code = ?', ['MBR-002']);

    await run('INSERT INTO loans (member_id,book_id,loan_date,due_date,return_date,status) VALUES (?,?,?,?,?,?)', [budiMember.id, 1, '2026-04-01', '2026-04-15', '2026-04-13', 'returned']);
    await run('INSERT INTO loans (member_id,book_id,loan_date,due_date,return_date,status) VALUES (?,?,?,?,?,?)', [budiMember.id, 3, '2026-04-10', '2026-04-24', null, 'borrowed']);
    await run('INSERT INTO loans (member_id,book_id,loan_date,due_date,return_date,status) VALUES (?,?,?,?,?,?)', [sitiMember.id, 2, '2026-04-05', '2026-04-19', null, 'borrowed']);
    await run('INSERT INTO loans (member_id,book_id,loan_date,due_date,return_date,status) VALUES (?,?,?,?,?,?)', [sitiMember.id, 7, '2026-03-20', '2026-04-03', null, 'overdue']);

    console.log('✅ Database seeded!');
  }
}

module.exports = { db, run, get, all, initDB };
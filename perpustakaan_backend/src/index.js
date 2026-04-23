const express = require('express');
const cors = require('cors');
const { initDB } = require('./config/database');
const routes = require('./routes');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors({
  origin: '*',
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Request logger
app.use((req, res, next) => {
  console.log(`[${new Date().toISOString()}] ${req.method} ${req.path}`);
  next();
});

// Init DB
initDB().then(() => {
  console.log('Database ready!');
}).catch(console.error);

// Routes
app.use('/api', routes);

// Health check
app.get('/', (req, res) => {
  res.json({
    message: '📚 Perpustakaan API v1.0',
    status: 'running',
    endpoints: {
      auth: ['/api/auth/register', '/api/auth/login', '/api/auth/profile'],
      books: ['/api/books', '/api/books/:id', '/api/books/genres'],
      members: ['/api/members', '/api/members/:id'],
      loans: ['/api/loans', '/api/my-loans'],
      dashboard: '/api/dashboard'
    }
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({ success: false, message: 'Endpoint tidak ditemukan.' });
});

// Error handler
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ success: false, message: 'Internal server error.' });
});

app.listen(PORT, () => {
  console.log(`\n🚀 Server berjalan di http://localhost:${PORT}`);
  console.log(`📚 Perpustakaan API siap digunakan!\n`);
  console.log('👤 Akun Demo:');
  console.log('   Admin  - admin@perpus.com / admin123');
  console.log('   Member - budi@email.com  / password123\n');
}); 
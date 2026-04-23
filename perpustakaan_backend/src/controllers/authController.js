const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { get, run } = require('../config/database');
const { JWT_SECRET } = require('../middleware/auth');

const register = async (req, res) => {
  try {
    const { name, email, password, address, phone } = req.body;
    if (!name || !email || !password)
      return res.status(400).json({ success: false, message: 'Nama, email, dan password wajib diisi.' });

    const existing = await get('SELECT id FROM users WHERE email = ?', [email]);
    if (existing) return res.status(409).json({ success: false, message: 'Email sudah terdaftar.' });

    const hashedPassword = bcrypt.hashSync(password, 10);
    const result = await run('INSERT INTO users (name,email,password) VALUES (?,?,?)', [name, email, hashedPassword]);

    const memberCode = `MBR-${String(result.lastID).padStart(3, '0')}`;
    await run('INSERT INTO members (user_id,member_code,address,phone) VALUES (?,?,?,?)', [result.lastID, memberCode, address || '', phone || '']);

    res.status(201).json({ success: true, message: 'Registrasi berhasil!', data: { member_code: memberCode } });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

const login = async (req, res) => {
  try {
    const { email, password } = req.body;
    if (!email || !password)
      return res.status(400).json({ success: false, message: 'Email dan password wajib diisi.' });

    const user = await get('SELECT * FROM users WHERE email = ?', [email]);
    if (!user) return res.status(401).json({ success: false, message: 'Email atau password salah.' });

    const valid = bcrypt.compareSync(password, user.password);
    if (!valid) return res.status(401).json({ success: false, message: 'Email atau password salah.' });

    const member = await get('SELECT * FROM members WHERE user_id = ?', [user.id]);

    const token = jwt.sign(
      { id: user.id, email: user.email, name: user.name, role: user.role, member_id: member?.id },
      JWT_SECRET,
      { expiresIn: '7d' }
    );

    res.json({
      success: true, message: 'Login berhasil!',
      data: {
        token,
        user: { id: user.id, name: user.name, email: user.email, role: user.role },
        member: member ? { id: member.id, member_code: member.member_code, status: member.status } : null
      }
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

const getProfile = async (req, res) => {
  try {
    const user = await get('SELECT id,name,email,role,created_at FROM users WHERE id = ?', [req.user.id]);
    const member = await get('SELECT * FROM members WHERE user_id = ?', [req.user.id]);
    res.json({ success: true, data: { user, member } });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

module.exports = { register, login, getProfile };
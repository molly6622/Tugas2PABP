# 📚 Aplikasi Perpustakaan Digital
**Tugas 2 - Pengembangan Aplikasi Berbasis Platform**

Aplikasi mobile perpustakaan menggunakan Flutter + Node.js REST API dengan autentikasi JWT.

---

## 🏗️ Arsitektur

```
BACKEND (Node.js/Express)          FLUTTER APP
├── src/
│   ├── config/
│   │   └── database.js            lib/
│   ├── controllers/               ├── models/
│   │   ├── authController.js      │   ├── book.dart
│   │   ├── bookController.js      │   └── models.dart (User, Loan, dll)
│   │   └── libraryController.js   ├── services/
│   ├── middleware/                │   └── api_service.dart
│   │   └── auth.js (JWT)          ├── providers/        ← State Management
│   ├── routes/                    │   ├── auth_provider.dart
│   │   └── index.js               │   └── providers.dart (Book, Loan, Member)
│   └── index.js                   ├── screens/
└── perpustakaan.db (SQLite)       │   ├── login_screen.dart
                                   │   ├── home_screen.dart
                                   │   ├── books_screen.dart
                                   │   ├── book_detail_screen.dart
                                   │   ├── book_form_screen.dart
                                   │   ├── loans_screen.dart
                                   │   ├── dashboard_screen.dart
                                   │   └── profile_screen.dart
                                   ├── utils/
                                   │   └── theme.dart
                                   └── main.dart
```

---

## 🚀 Cara Menjalankan

### 1. Backend (Node.js)

```bash
cd perpustakaan_backend
npm install
npm start
```

Server berjalan di: `http://localhost:3000`

**Akun Demo:**
| Role   | Email                | Password     |
|--------|----------------------|--------------|
| Admin  | admin@perpus.com     | admin123     |
| Member | budi@email.com       | password123  |
| Member | siti@email.com       | password123  |

---

### 2. Flutter App

**Langkah 1 – Sesuaikan URL Backend**

Buka `lib/services/api_service.dart`, ubah `baseUrl`:

```dart
// Emulator Android (default)
static const String baseUrl = 'http://10.0.2.2:3000/api';

// Device fisik – ganti dengan IP lokal komputer kamu
// static const String baseUrl = 'http://192.168.1.xxx:3000/api';
```

Cek IP lokal: `ipconfig` (Windows) atau `ifconfig` (Mac/Linux)

**Langkah 2 – Install dependencies**

```bash
cd perpustakaan_flutter
flutter pub get
```

**Langkah 3 – Jalankan**

```bash
flutter run
```

---

## 📱 Fitur Aplikasi

### Fitur Wajib ✅
- [x] **Layered Architecture**: Models → Services → Providers → Screens → Widgets
- [x] **Integrasi REST API**: HTTP requests + JSON parsing
- [x] **Autentikasi JWT**: Login, simpan token di SharedPreferences, kirim di setiap request header
- [x] **State Management (Provider)**: Three-state UI — loading, error, data
- [x] **Navigasi antar halaman**: Bottom navigation, push/pop routes

### Fitur Tambahan ✅ (Nilai Lebih)
- [x] **CRUD Buku** (Admin): Tambah, Edit, Hapus buku
- [x] **Proses Pengembalian** (Admin): Tandai buku sebagai dikembalikan
- [x] **Pencarian & Filter**: Search by judul/penulis + filter by genre
- [x] **Dashboard Admin**: Statistik total buku, anggota, peminjaman aktif, keterlambatan
- [x] **Infinite Scroll**: Pagination otomatis saat scroll
- [x] **Pull-to-refresh**: Tarik layar untuk refresh data
- [x] **Shimmer Loading**: Skeleton loading animation
- [x] **Role-based UI**: Tampilan berbeda untuk Admin vs Member
- [x] **Persistent Login**: Token tersimpan, tidak perlu login ulang
- [x] **Git Version Control**: Commit riwayat jelas

---

## 🔑 Endpoint API

| Method | Endpoint              | Auth   | Role   | Keterangan                  |
|--------|-----------------------|--------|--------|-----------------------------|
| POST   | /api/auth/register    | ❌     | -      | Registrasi anggota baru     |
| POST   | /api/auth/login       | ❌     | -      | Login, mendapat JWT token   |
| GET    | /api/auth/profile     | ✅     | All    | Info profil pengguna        |
| GET    | /api/books            | ✅     | All    | Daftar buku (search, filter)|
| GET    | /api/books/:id        | ✅     | All    | Detail buku                 |
| GET    | /api/books/genres     | ✅     | All    | Daftar genre                |
| POST   | /api/books            | ✅     | Admin  | Tambah buku                 |
| PUT    | /api/books/:id        | ✅     | Admin  | Edit buku                   |
| DELETE | /api/books/:id        | ✅     | Admin  | Hapus buku                  |
| GET    | /api/members          | ✅     | Admin  | Daftar anggota              |
| GET    | /api/loans            | ✅     | Admin  | Semua peminjaman            |
| POST   | /api/loans            | ✅     | Admin  | Buat peminjaman baru        |
| PUT    | /api/loans/:id/return | ✅     | Admin  | Proses pengembalian         |
| GET    | /api/my-loans         | ✅     | All    | Peminjaman milik user       |
| GET    | /api/dashboard        | ✅     | All    | Statistik dasbor            |

---

## 🎨 Tech Stack

| Layer       | Teknologi                    |
|-------------|------------------------------|
| Mobile UI   | Flutter (Dart)               |
| State Mgmt  | Provider + ChangeNotifier    |
| HTTP Client | http package                 |
| Storage     | shared_preferences (JWT)     |
| Fonts       | Google Fonts (Playfair + Lato)|
| Backend     | Node.js + Express.js         |
| Database    | SQLite (better-sqlite3)      |
| Auth        | JWT (jsonwebtoken)           |
| Password    | bcryptjs                     |

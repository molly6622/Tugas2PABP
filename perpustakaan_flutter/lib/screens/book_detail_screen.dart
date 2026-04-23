import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';
import '../services/api_service.dart';

class BookDetailScreen extends StatefulWidget {
  final int bookId;
  const BookDetailScreen({super.key, required this.bookId});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookProvider>().fetchBookDetail(widget.bookId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<BookProvider>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Builder(builder: (_) {
        if (prov.state == DataState.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (prov.state == DataState.error || prov.selectedBook == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: AppTheme.error),
                const SizedBox(height: 16),
                Text(prov.error ?? 'Gagal memuat detail buku'),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Kembali')),
              ],
            ),
          );
        }

        final book = prov.selectedBook!;
        const genreColor = AppTheme.primaryLight;

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.primary, AppTheme.primaryLight],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 60),
                      Container(
                        width: 110,
                        height: 150,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white30, width: 2),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
                        ),
                        child: Center(
                          child: Text(
                            book.title.substring(0, book.title.length.clamp(0, 2)).toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22)),
                    const SizedBox(height: 8),
                    Text('oleh ${book.author}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.primaryLight, fontStyle: FontStyle.italic)),
                    const SizedBox(height: 16),
                    // Tags
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (book.genre != null) _chip(book.genre!, Icons.label_outline, genreColor),
                        if (book.year != null) _chip('${book.year}', Icons.calendar_today_outlined, AppTheme.textMedium),
                        _chip(book.stock > 0 ? '${book.stock} Tersedia' : 'Habis', Icons.inventory_2_outlined,
                            book.stock > 0 ? AppTheme.success : AppTheme.error),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Info card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _infoRow('Penerbit', book.publisher ?? '-', Icons.business_outlined),
                            const Divider(height: 16),
                            _infoRow('ISBN', book.isbn ?? '-', Icons.qr_code_outlined),
                            const Divider(height: 16),
                            _infoRow('Tahun Terbit', book.year?.toString() ?? '-', Icons.calendar_today_outlined),
                            const Divider(height: 16),
                            _infoRow('Stok', '${book.stock} buku', Icons.inventory_outlined),
                          ],
                        ),
                      ),
                    ),
                    if (book.description != null) ...[
                      const SizedBox(height: 24),
                      Text('Deskripsi', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(book.description!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.7)),
                    ],
                    // Tombol Pinjam
Consumer<AuthProvider>(
  builder: (context, auth, _) {
    if (auth.isAdmin) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: ElevatedButton.icon(
        onPressed: book.stock <= 0 ? null : () async {
          try {
            await ApiService.borrowBook(book.id);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('✅ Buku berhasil dipinjam! Tenggat 14 hari.'), backgroundColor: AppTheme.success),
              );
              context.read<BookProvider>().fetchBookDetail(book.id);
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(e.toString()), backgroundColor: AppTheme.error),
              );
            }
          }
        },
        icon: const Icon(Icons.bookmark_add_outlined),
        label: Text(book.stock <= 0 ? 'STOK HABIS' : 'PINJAM BUKU INI'),
        style: ElevatedButton.styleFrom(
          backgroundColor: book.stock <= 0 ? Colors.grey : AppTheme.primary,
          minimumSize: const Size(double.infinity, 50),
        ),
      ),
    );
  },
),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _chip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.primary),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(color: AppTheme.textLight, fontSize: 13)),
        const Spacer(),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      ],
    );
  }
}

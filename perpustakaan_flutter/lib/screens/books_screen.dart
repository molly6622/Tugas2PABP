import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/book.dart';
import '../providers/providers.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';
import 'book_detail_screen.dart';
import 'book_form_screen.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});
  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 200) {
      final provider = context.read<BookProvider>();
      if (!provider.isLoading && provider.hasMore) {
        provider.fetchBooks();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookProv = context.watch<BookProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Katalog Buku'),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primary, AppTheme.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.local_library_rounded, size: 48, color: Colors.white24),
                ),
              ),
            ),
            actions: [
             IconButton(
               icon: const Icon(Icons.add_circle_outline, color: Colors.white),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookFormScreen())),
              ),
            ],
          ),
        ],
        body: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: 'Cari judul, penulis, ISBN...',
                  prefixIcon: const Icon(Icons.search, color: AppTheme.primary),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchCtrl.clear();
                            bookProv.setSearch('');
                          },
                        )
                      : null,
                ),
                onChanged: (v) {
                  setState(() {});
                  Future.delayed(const Duration(milliseconds: 500), () {
                    if (_searchCtrl.text == v) bookProv.setSearch(v);
                  });
                },
              ),
            ),
            // Genre filter chips
            if (bookProv.genres.isNotEmpty)
              SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: bookProv.genres.length,
                  itemBuilder: (_, i) {
                    final genre = bookProv.genres[i];
                    final selected = bookProv.selectedGenre == genre;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(genre),
                        selected: selected,
                        onSelected: (_) => bookProv.setGenre(genre),
                        selectedColor: AppTheme.primary,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : AppTheme.textMedium,
                          fontSize: 12,
                          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                        ),
                        backgroundColor: Colors.white,
                        checkmarkColor: Colors.white,
                        showCheckmark: false,
                        side: BorderSide(color: selected ? AppTheme.primary : Colors.grey.shade300),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 8),
            // Content
            Expanded(child: _buildContent(bookProv, auth)),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BookProvider prov, AuthProvider auth) {
    // Loading state (first load)
    if (prov.state == DataState.loading && prov.books.isEmpty) {
      return _buildShimmer();
    }
    // Error state
    if (prov.state == DataState.error && prov.books.isEmpty) {
      return _buildError(prov);
    }
    // Empty state
    if (prov.books.isEmpty) {
      return _buildEmpty();
    }
    // Success state
    return RefreshIndicator(
      onRefresh: () => prov.fetchBooks(refresh: true),
      child: ListView.builder(
        controller: _scrollCtrl,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: prov.books.length + (prov.hasMore ? 1 : 0),
        itemBuilder: (_, i) {
          if (i == prov.books.length) {
            return const Center(child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ));
          }
          return _BookCard(book: prov.books[i], isAdmin: auth.isAdmin, provider: prov);
        },
      ),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 120,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 80,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Container(height: 16, width: double.infinity, color: Colors.grey.shade300),
                    Container(height: 12, width: 150, color: Colors.grey.shade300),
                    Container(height: 12, width: 100, color: Colors.grey.shade300),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildError(BookProvider prov) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 64, color: AppTheme.textLight),
            const SizedBox(height: 16),
            Text('Gagal memuat data', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(prov.error ?? '', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => prov.fetchBooks(refresh: true),
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_rounded, size: 64, color: AppTheme.textLight),
          const SizedBox(height: 16),
          Text('Tidak ada buku ditemukan', style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  final Book book;
  final bool isAdmin;
  final BookProvider provider;

  const _BookCard({required this.book, required this.isAdmin, required this.provider});

  @override
  Widget build(BuildContext context) {
    final genreColors = {
      'Novel': const Color(0xFF4C51BF),
      'Sastra': const Color(0xFF2C7A7B),
      'Romansa': const Color(0xFFB7245C),
      'Fantasi': const Color(0xFF553C9A),
      'Filosofi': const Color(0xFF744210),
      'Self-Help': const Color(0xFF276749),
      'Non-Fiksi': const Color(0xFF2A4365),
      'Thriller': const Color(0xFF742A2A),
    };
    final genreColor = genreColors[book.genre] ?? AppTheme.primary;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailScreen(bookId: book.id))),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Cover placeholder
              Container(
                width: 72,
                height: 96,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [genreColor, genreColor.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    book.title.substring(0, book.title.length.clamp(0, 2)).toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title, style: Theme.of(context).textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(book.author, style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (book.genre != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: genreColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: genreColor.withOpacity(0.3)),
                            ),
                            child: Text(book.genre!, style: TextStyle(fontSize: 10, color: genreColor, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Icon(
                          book.stock > 0 ? Icons.check_circle_outline : Icons.cancel_outlined,
                          size: 14,
                          color: book.stock > 0 ? AppTheme.success : AppTheme.error,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          book.stock > 0 ? '${book.stock} tersedia' : 'Habis',
                          style: TextStyle(fontSize: 11, color: book.stock > 0 ? AppTheme.success : AppTheme.error),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
                PopupMenuButton<String>(
                  onSelected: (v) async {
                    if (v == 'edit') {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => BookFormScreen(book: book)));
                    } else if (v == 'delete') {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Hapus Buku'),
                          content: Text('Hapus "${book.title}"?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus', style: TextStyle(color: AppTheme.error))),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        final ok = await provider.deleteBook(book.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(ok ? 'Buku dihapus' : provider.error ?? 'Gagal'),
                            backgroundColor: ok ? AppTheme.success : AppTheme.error,
                          ));
                        }
                      }
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 8), Text('Edit')])),
                    const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, size: 18, color: AppTheme.error), SizedBox(width: 8), Text('Hapus', style: TextStyle(color: AppTheme.error))])),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

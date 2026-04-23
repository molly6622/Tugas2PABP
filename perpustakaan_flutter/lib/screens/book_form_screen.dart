import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/book.dart';
import '../providers/providers.dart';
import '../utils/theme.dart';

class BookFormScreen extends StatefulWidget {
  final Book? book;
  const BookFormScreen({super.key, this.book});

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _authorCtrl;
  late final TextEditingController _isbnCtrl;
  late final TextEditingController _publisherCtrl;
  late final TextEditingController _yearCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _descCtrl;
  String? _selectedGenre;

  final List<String> _genres = ['Novel', 'Sastra', 'Romansa', 'Fantasi', 'Filosofi', 'Self-Help', 'Non-Fiksi', 'Thriller', 'Puisi', 'Biografi', 'Lainnya'];

  bool get isEdit => widget.book != null;

  @override
  void initState() {
    super.initState();
    final b = widget.book;
    _titleCtrl = TextEditingController(text: b?.title ?? '');
    _authorCtrl = TextEditingController(text: b?.author ?? '');
    _isbnCtrl = TextEditingController(text: b?.isbn ?? '');
    _publisherCtrl = TextEditingController(text: b?.publisher ?? '');
    _yearCtrl = TextEditingController(text: b?.year?.toString() ?? '');
    _stockCtrl = TextEditingController(text: b?.stock.toString() ?? '1');
    _descCtrl = TextEditingController(text: b?.description ?? '');
    _selectedGenre = b?.genre;
  }

  @override
  void dispose() {
    _titleCtrl.dispose(); _authorCtrl.dispose(); _isbnCtrl.dispose();
    _publisherCtrl.dispose(); _yearCtrl.dispose(); _stockCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final prov = context.read<BookProvider>();
    final data = {
      'title': _titleCtrl.text.trim(),
      'author': _authorCtrl.text.trim(),
      'isbn': _isbnCtrl.text.trim(),
      'publisher': _publisherCtrl.text.trim(),
      'year': int.tryParse(_yearCtrl.text),
      'stock': int.tryParse(_stockCtrl.text) ?? 1,
      'description': _descCtrl.text.trim(),
      'genre': _selectedGenre,
    };

    bool ok;
    if (isEdit) {
      ok = await prov.updateBook(widget.book!.id, data);
    } else {
      ok = await prov.createBook(data);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? (isEdit ? 'Buku berhasil diperbarui!' : 'Buku berhasil ditambahkan!') : (prov.error ?? 'Gagal')),
        backgroundColor: ok ? AppTheme.success : AppTheme.error,
      ));
      if (ok) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<BookProvider>();
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Buku' : 'Tambah Buku')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(_titleCtrl, 'Judul Buku *', Icons.book_outlined, (v) => v!.isEmpty ? 'Wajib diisi' : null),
              const SizedBox(height: 16),
              _field(_authorCtrl, 'Penulis *', Icons.person_outline, (v) => v!.isEmpty ? 'Wajib diisi' : null),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedGenre,
                decoration: const InputDecoration(labelText: 'Genre', prefixIcon: Icon(Icons.label_outline, color: AppTheme.primary)),
                items: _genres.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                onChanged: (v) => setState(() => _selectedGenre = v),
              ),
              const SizedBox(height: 16),
              _field(_isbnCtrl, 'ISBN', Icons.qr_code_outlined, null),
              const SizedBox(height: 16),
              _field(_publisherCtrl, 'Penerbit', Icons.business_outlined, null),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _field(_yearCtrl, 'Tahun Terbit', Icons.calendar_today_outlined, null, keyboard: TextInputType.number)),
                  const SizedBox(width: 16),
                  Expanded(child: _field(_stockCtrl, 'Stok', Icons.inventory_2_outlined, (v) => int.tryParse(v ?? '') == null ? 'Angka' : null, keyboard: TextInputType.number)),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Deskripsi', prefixIcon: Icon(Icons.description_outlined, color: AppTheme.primary), alignLabelWithHint: true),
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: prov.isLoading ? null : _save,
                icon: prov.isLoading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : Icon(isEdit ? Icons.save_outlined : Icons.add_circle_outline),
                label: Text(isEdit ? 'SIMPAN PERUBAHAN' : 'TAMBAH BUKU'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon, String? Function(String?)? validator, {TextInputType? keyboard}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, color: AppTheme.primary)),
      validator: validator,
    );
  }
}

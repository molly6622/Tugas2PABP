import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';

class LoansScreen extends StatefulWidget {
  const LoansScreen({super.key});
  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    final isAdmin = context.read<AuthProvider>().isAdmin;
    _tabCtrl = TabController(length: isAdmin ? 3 : 2, vsync: this);
    _tabCtrl.addListener(() {
      if (!_tabCtrl.indexIsChanging) _loadData();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  void _loadData() {
    final isAdmin = context.read<AuthProvider>().isAdmin;
    final prov = context.read<LoanProvider>();
    if (isAdmin) {
      final statuses = [null, 'borrowed', 'returned'];
      prov.fetchAllLoans(status: statuses[_tabCtrl.index]);
    } else {
      prov.fetchMyLoans();
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    final prov = context.watch<LoanProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(isAdmin ? 'Data Peminjaman' : 'Pinjaman Saya'),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: AppTheme.accent,
          tabs: isAdmin
              ? const [Tab(text: 'Semua'), Tab(text: 'Dipinjam'), Tab(text: 'Kembali')]
              : const [Tab(text: 'Aktif'), Tab(text: 'Riwayat')],
        ),
      ),
      body: Builder(builder: (_) {
        // Loading
        if (prov.state == DataState.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        // Error
        if (prov.state == DataState.error) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: AppTheme.error),
                const SizedBox(height: 16),
                Text(prov.error ?? 'Gagal memuat data'),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: _loadData, child: const Text('Coba Lagi')),
              ],
            ),
          );
        }

        // Filter loans by tab
        List<Loan> displayed;
        if (isAdmin) {
          displayed = prov.loans;
        } else {
          // Member: tab 0 = active, tab 1 = returned
          displayed = prov.loans.where((l) {
            if (_tabCtrl.index == 0) return l.returnDate == null;
            return l.returnDate != null;
          }).toList();
        }

        if (displayed.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.inbox_outlined, size: 64, color: AppTheme.textLight),
                const SizedBox(height: 16),
                Text('Tidak ada data peminjaman', style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _loadData(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: displayed.length,
            itemBuilder: (_, i) => _LoanCard(loan: displayed[i], isAdmin: isAdmin, onReturn: () async {
              final ok = isAdmin 
            ? await prov.returnBook(displayed[i].id)
            : await prov.cancelLoan(displayed[i].id);
        if (context.mounted) {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(ok ? (isAdmin ? '✅ Buku dikembalikan' : '✅ Pinjaman dibatalkan') : prov.error ?? 'Gagal'),
           backgroundColor: ok ? AppTheme.success : AppTheme.error,
             ));
              if (ok) _loadData();
              }
            }),
          ),
        );
      }),
    );
  }
}

class _LoanCard extends StatelessWidget {
  final Loan loan;
  final bool isAdmin;
  final VoidCallback onReturn;

  const _LoanCard({required this.loan, required this.isAdmin, required this.onReturn});

  @override
  Widget build(BuildContext context) {
    final statusColors = {
      'Dipinjam': AppTheme.primaryLight,
      'Dikembalikan': AppTheme.success,
      'Terlambat': AppTheme.error,
    };
    final statusIcons = {
      'Dipinjam': Icons.book_outlined,
      'Dikembalikan': Icons.check_circle_outline,
      'Terlambat': Icons.warning_amber_outlined,
    };
    final statusLabel = loan.statusLabel;
    final color = statusColors[statusLabel] ?? AppTheme.textMedium;
    final icon = statusIcons[statusLabel] ?? Icons.book_outlined;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    loan.bookTitle ?? 'Buku #${loan.bookId}',
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 12, color: color),
                      const SizedBox(width: 4),
                      Text(statusLabel, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
            if (loan.author != null) ...[
              const SizedBox(height: 4),
              Text('oleh ${loan.author}', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
            ],
            if (isAdmin && loan.memberName != null) ...[
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.person_outline, size: 14, color: AppTheme.textLight),
                const SizedBox(width: 4),
                Text('${loan.memberName} (${loan.memberCode ?? ''})', style: Theme.of(context).textTheme.bodySmall),
              ]),
            ],
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                _dateInfo(context, 'Pinjam', loan.loanDate, Icons.login_outlined),
                const SizedBox(width: 16),
                _dateInfo(context, 'Tenggat', loan.dueDate, Icons.event_outlined, color: loan.isOverdue ? AppTheme.error : null),
                if (loan.returnDate != null) ...[
                  const SizedBox(width: 16),
                  _dateInfo(context, 'Kembali', loan.returnDate!, Icons.logout_outlined, color: AppTheme.success),
                ],
              ],
            ),

            if (!isAdmin && loan.returnDate == null) ...[
  const SizedBox(height: 12),
  SizedBox(
    width: double.infinity,
    child: OutlinedButton.icon(
      onPressed: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Batalkan Pinjaman'),
            content: Text('Batalkan pinjaman "${loan.bookTitle}"?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Tidak')),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
                child: const Text('Ya, Batalkan'),
              ),
            ],
          ),
        );
        if (confirm == true) onReturn();
      },
      icon: const Icon(Icons.cancel_outlined, color: AppTheme.error),
      label: const Text('Batalkan Pinjaman', style: TextStyle(color: AppTheme.error)),
      style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.error)),
    ),
  ),
],

            if (isAdmin && loan.returnDate == null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Konfirmasi Pengembalian'),
                        content: Text('Tandai "${loan.bookTitle}" sebagai dikembalikan?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Ya, Kembalikan')),
                        ],
                      ),
                    );
                    if (confirm == true) onReturn();
                  },
                  icon: const Icon(Icons.assignment_return_outlined),
                  label: const Text('Proses Pengembalian'),
                  style: OutlinedButton.styleFrom(foregroundColor: AppTheme.primary, side: const BorderSide(color: AppTheme.primary)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _dateInfo(BuildContext context, String label, String date, IconData icon, {Color? color}) {
    return Flexible(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 10, color: AppTheme.textLight)),
          const SizedBox(height: 2),
          Row(
            children: [
              Icon(icon, size: 12, color: color ?? AppTheme.textMedium),
              const SizedBox(width: 4),
              Flexible(child: Text(_formatDate(date), style: TextStyle(fontSize: 12, color: color ?? AppTheme.textMedium, fontWeight: FontWeight.w600))),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(String date) {
    try {
      final d = DateTime.parse(date);
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
      return '${d.day} ${months[d.month - 1]} ${d.year}';
    } catch (_) {
      return date;
    }
  }
}

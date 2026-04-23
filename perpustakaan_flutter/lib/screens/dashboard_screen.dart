import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LoanProvider>().fetchDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<LoanProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              title: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Selamat datang,', style: TextStyle(fontSize: 11, color: Colors.white70, fontFamily: 'Lato')),
                  Text(auth.user?.name ?? 'Admin', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primary, AppTheme.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Icon(Icons.local_library_rounded, size: 80, color: Colors.white.withOpacity(0.15)),
                  ),
                ),
              ),
            ),
          ),
          if (prov.state == DataState.loading)
            const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
          else if (prov.state == DataState.error)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: AppTheme.error),
                    const SizedBox(height: 16),
                    Text(prov.error ?? 'Gagal memuat dasbor'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => prov.fetchDashboard(),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          else if (prov.stats != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats grid
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.6,
                      children: [
                        _StatCard('Total Buku', prov.stats!.totalBooks.toString(), Icons.menu_book_rounded, AppTheme.primary),
                        _StatCard('Total Anggota', prov.stats!.totalMembers.toString(), Icons.people_rounded, AppTheme.primaryLight),
                        _StatCard('Dipinjam', prov.stats!.activeLoans.toString(), Icons.bookmark_rounded, AppTheme.warning),
                        _StatCard('Terlambat', prov.stats!.overdueLoans.toString(), Icons.warning_rounded, AppTheme.error),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Recent loans
                    Text('Peminjaman Terbaru', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    if (prov.stats!.recentLoans.isEmpty)
                      const Center(child: Text('Belum ada peminjaman'))
                    else
                      ...prov.stats!.recentLoans.map((loan) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primary.withOpacity(0.1),
                            child: const Icon(Icons.book_outlined, color: AppTheme.primary),
                          ),
                          title: Text(loan.bookTitle ?? 'Buku', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          subtitle: Text(loan.memberName ?? '-', style: const TextStyle(fontSize: 12)),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: (loan.returnDate != null ? AppTheme.success : (loan.isOverdue ? AppTheme.error : AppTheme.warning)).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              loan.statusLabel,
                              style: TextStyle(
                                fontSize: 10,
                                color: loan.returnDate != null ? AppTheme.success : (loan.isOverdue ? AppTheme.error : AppTheme.warning),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      )),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard(this.title, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 28),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
                  child: Icon(icon, color: color, size: 14),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
                Text(title, style: const TextStyle(fontSize: 12, color: AppTheme.textLight)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

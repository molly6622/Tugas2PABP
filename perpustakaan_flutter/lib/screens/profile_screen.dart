import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final member = auth.authData?.member;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            title: const Text('Profil Saya'),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primary, AppTheme.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 60),
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: AppTheme.accent,
                      child: Text(
                        (user?.name ?? 'U').substring(0, 1).toUpperCase(),
                        style: const TextStyle(fontSize: 36, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(user?.name ?? '', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        auth.isAdmin ? '👑 Administrator' : '📚 Anggota',
                        style: const TextStyle(color: Colors.white, fontSize: 12),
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Info Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Informasi Akun', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 16),
                          _infoRow(context, 'Email', user?.email ?? '-', Icons.email_outlined),
                          const Divider(height: 20),
                          _infoRow(context, 'Role', auth.isAdmin ? 'Administrator' : 'Member', Icons.badge_outlined),
                          if (member != null) ...[
                            const Divider(height: 20),
                            _infoRow(context, 'Kode Anggota', member.memberCode, Icons.card_membership_outlined),
                            const Divider(height: 20),
                            _infoRow(context, 'Status', member.status == 'active' ? '✅ Aktif' : '❌ Nonaktif', Icons.circle_outlined),
                            if (member.phone != null && member.phone!.isNotEmpty) ...[
                              const Divider(height: 20),
                              _infoRow(context, 'Telepon', member.phone!, Icons.phone_outlined),
                            ],
                            if (member.address != null && member.address!.isNotEmpty) ...[
                              const Divider(height: 20),
                              _infoRow(context, 'Alamat', member.address!, Icons.home_outlined),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // App Info
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tentang Aplikasi', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 16),
                          _infoRow(context, 'Versi', '1.0.0', Icons.info_outline),
                          const Divider(height: 20),
                          _infoRow(context, 'Framework', 'Flutter', Icons.flutter_dash),
                          const Divider(height: 20),
                          _infoRow(context, 'Backend', 'Node.js + Express + SQLite', Icons.storage_outlined),
                          const Divider(height: 20),
                          _infoRow(context, 'State Mgmt', 'Provider', Icons.settings_outlined),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  // Logout
                  OutlinedButton.icon(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Keluar'),
                          content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
                              child: const Text('Keluar'),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true && context.mounted) {
                        await context.read<AuthProvider>().logout();
                      }
                    },
                    icon: const Icon(Icons.logout_rounded, color: AppTheme.error),
                    label: const Text('Keluar dari Akun', style: TextStyle(color: AppTheme.error)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.error),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(BuildContext context, String label, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppTheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}

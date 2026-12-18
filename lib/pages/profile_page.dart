import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_state.dart';
import '../state/reading_list_state.dart';
import '../state/review_state.dart';
import '../state/theme_state.dart';

/// Tab 4: Halaman profil mahasiswa, preferensi tampilan, dan logout.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar Akun'),
        content: const Text('Apakah Anda yakin ingin keluar dari BukuKampus?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<AuthState>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final totalBooks =
        context.select<ReadingListState, int>((state) => state.totalCount);
    final totalReviews =
        context.select<ReviewState, int>((state) => state.totalCount);
    final themeState = context.watch<ThemeState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Consumer<AuthState>(
            builder: (context, auth, child) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: scheme.primaryContainer,
                        child: Text(
                          auth.initials,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              auth.displayName.isEmpty
                                  ? 'Mahasiswa ITH'
                                  : auth.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              auth.email.isEmpty ? 'Belum masuk' : auth.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$totalBooks Buku • $totalReviews Ulasan Pribadi',
                              style: textTheme.labelMedium?.copyWith(
                                color: scheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Text(
                    'Pengaturan Tampilan',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SwitchListTile(
                  key: const Key('profile_dark_mode_switch'),
                  title: const Text('Mode Gelap'),
                  subtitle: const Text('Tema Material You gelap / terang'),
                  value: themeState.isDarkMode,
                  onChanged: themeState.setDarkMode,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  key: const Key('profile_grid_view_switch'),
                  title: const Text('Tampilan Grid'),
                  subtitle: const Text('Atur tampilan katalog buku (List / Grid)'),
                  value: themeState.isGridView,
                  onChanged: themeState.setGridView,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Sinkronisasi data cloud akan terhubung di Pertemuan 2 & 3.',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.cloud_sync_outlined),
            label: const Text('Sinkronisasi Data'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const Key('profile_logout_button'),
            onPressed: () => _confirmLogout(context),
            icon: Icon(Icons.logout, color: scheme.error),
            label: Text(
              'Keluar',
              style: TextStyle(color: scheme.error),
            ),
          ),
        ],
      ),
    );
  }
}

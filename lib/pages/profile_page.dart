import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/messaging_service.dart';
import '../state/auth_state.dart';
import '../state/reading_list_state.dart';
import '../state/review_state.dart';
import '../state/theme_state.dart';
import '../utils/app_colors.dart';
import 'notification_page.dart';
import 'reading_list_page.dart';

/// Halaman profil mahasiswa, preferensi tampilan, dan logout.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, this.onOpenReadingList});

  final VoidCallback? onOpenReadingList;

  // Membuka tab Riwayat Bacaan (daftar bacaan offline).
  void openOfflineReadingList(BuildContext context) {
    if (onOpenReadingList != null) {
      onOpenReadingList!();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ReadingListPage(),
      ),
    );
  }

  // Menghapus seluruh ulasan pribadi secara langsung saat tombol ditekan.
  void clearAllReviews(BuildContext context) {
    final reviewState = context.read<ReviewState>();
    if (reviewState.totalCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada ulasan untuk dihapus.'),
        ),
      );
      return;
    }

    reviewState.clearAll();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Seluruh ulasan berhasil dihapus.'),
      ),
    );
  }

  // Menghapus seluruh riwayat bacaan secara langsung saat tombol ditekan.
  void clearReadingHistory(BuildContext context) {
    final readingList = context.read<ReadingListState>();
    if (readingList.totalCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Riwayat bacaan sudah kosong.'),
        ),
      );
      return;
    }

    readingList.clearAll();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Seluruh riwayat bacaan berhasil dihapus.'),
      ),
    );
  }

  // Menampilkan dialog konfirmasi sebelum keluar dari akun.
  Future<void> confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar Akun'),
        content: const Text('Apakah Anda yakin ingin keluar dari BukuKampus?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthState>();
    final userName = auth.displayName.isEmpty ? 'Mahasiswa' : auth.displayName;
    final nimText = auth.nim.isEmpty ? 'NIM belum diisi' : 'NIM ${auth.nim}';
    final totalBooks =
        context.select<ReadingListState, int>((state) => state.totalCount);
    final themeState = context.watch<ThemeState>();

    final backgroundColor =
        isDark ? AppColors.darkBackground : AppColors.background;
    final cardColor =
        isDark ? AppColors.darkCardBackground : AppColors.cardBackground;
    final iconBoxColor =
        isDark ? AppColors.darkLavenderBlush : AppColors.primaryContainer;
    final iconBoxFg =
        isDark ? AppColors.darkOnLavenderBlush : AppColors.onPrimaryContainer;
    final avatarBg =
        isDark ? AppColors.darkLavenderBlush : AppColors.lavenderBlush;
    final avatarFg =
        isDark ? AppColors.darkOnLavenderBlush : AppColors.onLavenderBlush;
    final buttonBgColor = isDark
        ? AppColors.darkSurfaceContainerHigh
        : AppColors.surfaceContainerHigh;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;
    final textColor = isDark ? AppColors.darkText : AppColors.text;
    final secondaryTextColor =
        isDark ? AppColors.darkSecondaryText : AppColors.secondaryText;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;
    final errorColor = isDark ? AppColors.darkError : AppColors.error;
    final errorBgColor =
        isDark ? AppColors.darkErrorContainer : AppColors.errorContainer;
    final hasUnreadNotification = NotificationPage.hasUnread(
      lastSeenAt: themeState.lastSeenNotificationAt,
      readingItems: context.watch<ReadingListState>().allItems,
      reviews: context.watch<ReviewState>().reviews,
      pushMessages: context.watch<MessagingService>().receivedMessages,
      clearedAt: themeState.clearedNotificationsAt,
    );

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            // 1. Header Atas: Ikon Profil, Judul, Tema, Notifikasi, Logo ITH
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBoxColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.person_rounded,
                    size: 20,
                    color: iconBoxFg,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo $userName!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.badge_outlined,
                            size: 13,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              nimText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: secondaryTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Ubah tema terang atau gelap',
                  onPressed: () => themeState.setDarkMode(!themeState.isDarkMode),
                  style: IconButton.styleFrom(
                    backgroundColor: buttonBgColor,
                    foregroundColor: textColor,
                    minimumSize: const Size(40, 40),
                    padding: EdgeInsets.zero,
                  ),
                  icon: Icon(
                    themeState.isDarkMode
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'Notifikasi',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationPage(),
                      ),
                    );
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: buttonBgColor,
                    foregroundColor: textColor,
                    minimumSize: const Size(40, 40),
                    padding: EdgeInsets.zero,
                  ),
                  icon: Badge(
                    isLabelVisible: hasUnreadNotification,
                    smallSize: 8,
                    backgroundColor: errorColor,
                    child: const Icon(
                      Icons.notifications_outlined,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: borderColor),
                  ),
                  child: const CircleAvatar(
                    radius: 17,
                    backgroundColor: Colors.white,
                    backgroundImage: AssetImage('assets/images/ITHbulat.png'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 2. Kartu Identitas Mahasiswa
            Consumer<AuthState>(
              builder: (context, auth, child) {
                return Card(
                  color: cardColor,
                  elevation: 0,
                  margin: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: borderColor),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: avatarBg,
                          child: Text(
                            auth.initials,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: avatarFg,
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
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                auth.email.isEmpty ? 'Belum masuk' : auth.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  color: secondaryTextColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Mahasiswa · Teknik Informatika',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: secondaryTextColor,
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
            const SizedBox(height: 20),

            // 3. Bagian "Tampilan & Preferensi"
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                'Tampilan & Preferensi',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: secondaryTextColor,
                ),
              ),
            ),
            Card(
              color: cardColor,
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: borderColor),
              ),
              child: SwitchListTile(
                key: const Key('profile_dark_mode_switch'),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                secondary: Icon(
                  Icons.contrast_rounded,
                  color: primaryColor,
                ),
                title: Text(
                  'Mode Gelap',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                subtitle: Text(
                  'Tersimpan otomatis di perangkat',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: secondaryTextColor,
                  ),
                ),
                value: themeState.isDarkMode,
                onChanged: themeState.setDarkMode,
              ),
            ),
            const SizedBox(height: 20),

            // 4. Bagian "Sinkronisasi & Pengingat"
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                'Sinkronisasi & Pengingat',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: secondaryTextColor,
                ),
              ),
            ),
            Card(
              color: cardColor,
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: borderColor),
              ),
              child: ListTile(
                key: const Key('profile_offline_reading_tile'),
                onTap: () => openOfflineReadingList(context),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: Icon(
                  Icons.storage_rounded,
                  color: secondaryTextColor,
                ),
                title: Text(
                  'Bacaan Offline',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                subtitle: Text(
                  '$totalBooks buku tersimpan offline',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: secondaryTextColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 5. Tombol Hapus Riwayat Bacaan (langsung menghapus seluruh histori)
            OutlinedButton.icon(
              key: const Key('profile_clear_history_button'),
              onPressed: () => clearReadingHistory(context),
              style: OutlinedButton.styleFrom(
                backgroundColor: cardColor,
                foregroundColor: errorColor,
                minimumSize: const Size(double.infinity, 50),
                side: BorderSide(color: borderColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              icon: const Icon(Icons.delete_sweep_outlined, size: 20),
              label: const Text(
                'Hapus Riwayat Bacaan',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 6. Tombol Hapus Semua Ulasan
            OutlinedButton.icon(
              key: const Key('profile_clear_reviews_button'),
              onPressed: () => clearAllReviews(context),
              style: OutlinedButton.styleFrom(
                backgroundColor: cardColor,
                foregroundColor: errorColor,
                minimumSize: const Size(double.infinity, 50),
                side: BorderSide(color: borderColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
              label: const Text(
                'Hapus Semua Ulasan',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 7. Tombol Keluar dari Akun
            FilledButton.icon(
              key: const Key('profile_logout_button'),
              onPressed: () => confirmLogout(context),
              style: FilledButton.styleFrom(
                backgroundColor: errorBgColor,
                foregroundColor: errorColor,
                elevation: 0,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 20),
              label: const Text(
                'Keluar dari Akun',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

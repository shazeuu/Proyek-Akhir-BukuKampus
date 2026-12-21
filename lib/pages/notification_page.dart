import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/reading_item.dart';
import '../state/reading_list_state.dart';
import '../state/review_state.dart';
import '../utils/app_colors.dart';

/// Halaman daftar notifikasi pengingat membaca, referensi baru, dan sinkronisasi.
class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalReviews =
        context.select<ReviewState, int>((state) => state.totalCount);
    final readingList = context.watch<ReadingListState>().allItems;

    // Mengambil buku yang sedang dibaca untuk isi pengingat membaca.
    ReadingItem? activeReading;
    for (final item in readingList) {
      if (item.status == ReadingStatus.sedangDibaca) {
        activeReading = item;
        break;
      }
    }

    final backgroundColor =
        isDark ? AppColors.darkBackground : AppColors.background;
    final cardColor =
        isDark ? AppColors.darkCardBackground : AppColors.cardBackground;
    final buttonBgColor = isDark
        ? AppColors.darkSurfaceContainerHigh
        : AppColors.surfaceContainerHigh;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;
    final secondaryLabelColor =
        isDark ? AppColors.darkOnSkyBlue : AppColors.onSkyBlue;
    final tertiaryLabelColor =
        isDark ? AppColors.darkOnMintGreen : AppColors.onMintGreen;
    final textColor = isDark ? AppColors.darkText : AppColors.text;
    final secondaryTextColor =
        isDark ? AppColors.darkSecondaryText : AppColors.secondaryText;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    final yellowBg =
        isDark ? AppColors.darkButterYellow : AppColors.butterYellow;
    final yellowFg =
        isDark ? AppColors.darkOnButterYellow : AppColors.onButterYellow;
    final blueBg = isDark ? AppColors.darkSkyBlue : AppColors.skyBlue;
    final blueFg = isDark ? AppColors.darkOnSkyBlue : AppColors.onSkyBlue;
    final greenBg = isDark ? AppColors.darkMintGreen : AppColors.mintGreen;
    final greenFg = isDark ? AppColors.darkOnMintGreen : AppColors.onMintGreen;

    final notifications = [
      _NotificationItem(
        category: 'Pengingat Membaca',
        timeLabel: 'Hari ini',
        title: activeReading != null
            ? 'Waktunya lanjutkan ${activeReading.title}'
            : 'Waktunya lanjutkan Bab 4 Algoritma',
        description: activeReading != null
            ? 'Buku ini masih berstatus Sedang Dibaca. Luangkan 15 menit malam ini untuk melanjutkan bacaanmu.'
            : 'Kamu sudah mencapai 64% pada buku Algoritma & Struktur Data. Luangkan 15 menit malam ini.',
        icon: Icons.schedule_rounded,
        iconBgColor: yellowBg,
        iconColor: yellowFg,
        categoryColor: primaryColor,
        highlighted: true,
      ),
      _NotificationItem(
        category: 'Referensi Baru',
        timeLabel: 'Kemarin',
        title: 'Edisi baru Pengantar Sistem Basis Data',
        description:
            'Tersedia di katalog buku dan siap disimpan ke daftar bacaanmu.',
        icon: Icons.auto_stories_rounded,
        iconBgColor: blueBg,
        iconColor: blueFg,
        categoryColor: secondaryLabelColor,
        highlighted: false,
      ),
      _NotificationItem(
        category: 'Sinkronisasi Offline',
        timeLabel: '16 Des',
        title: '$totalReviews catatan berhasil disinkronkan',
        description:
            'Catatan ulasan pribadimu telah diperbarui dan tersimpan aman di cloud.',
        icon: Icons.cloud_done_rounded,
        iconBgColor: greenBg,
        iconColor: greenFg,
        categoryColor: tertiaryLabelColor,
        highlighted: false,
      ),
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Header Atas: Tombol Kembali & Judul "Notifikasi"
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Kembali',
                    onPressed: () => Navigator.pop(context),
                    style: IconButton.styleFrom(
                      backgroundColor: buttonBgColor,
                      foregroundColor: textColor,
                      minimumSize: const Size(40, 40),
                      padding: EdgeInsets.zero,
                    ),
                    icon: const Icon(Icons.arrow_back_rounded, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Notifikasi',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Daftar Kartu Notifikasi
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: notifications.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = notifications[index];

                  return Card(
                    color: cardColor,
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: item.highlighted
                          ? BorderSide(color: borderColor)
                          : BorderSide.none,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: item.iconBgColor,
                            child: Icon(
                              item.icon,
                              size: 20,
                              color: item.iconColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.category,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: item.categoryColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      item.timeLabel,
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: secondaryTextColor,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.title,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: textColor,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.description,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13,
                                    color: secondaryTextColor,
                                    height: 1.45,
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
            ),
          ],
        ),
      ),
    );
  }
}

// Model data sederhana untuk setiap item kartu notifikasi.
class _NotificationItem {
  const _NotificationItem({
    required this.category,
    required this.timeLabel,
    required this.title,
    required this.description,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.categoryColor,
    required this.highlighted,
  });

  final String category;
  final String timeLabel;
  final String title;
  final String description;
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final Color categoryColor;
  final bool highlighted;
}

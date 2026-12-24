import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/reading_item.dart';
import '../services/messaging_service.dart';
import '../state/catalog_state.dart';
import '../state/reading_list_state.dart';
import '../state/review_state.dart';
import '../state/theme_state.dart';
import '../utils/app_colors.dart';
import 'book_detail_page.dart';
import 'notification_page.dart';
import 'reading_list_page.dart';

/// Tab 1: Halaman katalog dan pencarian buku referensi kuliah.
class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key, this.onOpenReadingHistory});

  final VoidCallback? onOpenReadingHistory;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final TextEditingController searchController = TextEditingController();
  final List<String> categories = const [
    'Semua',
    'Informatika',
    'Basis Data',
    'RPL',
    'Jaringan',
  ];

  String selectedCategory = 'Semua';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Menjalankan pencarian buku dan menyimpan kata kunci ke riwayat.
  void runSearch([String? preset]) {
    final keyword = (preset ?? searchController.text).trim();
    if (preset != null) {
      searchController.text = preset;
    }
    if (keyword.isNotEmpty) {
      selectedCategory = 'Semua';
    }
    context.read<CatalogState>().search(keyword);
    if (keyword.isNotEmpty) {
      context.read<ThemeState>().addSearchHistory(keyword);
    }
    setState(() {});
  }

  // Membersihkan teks pencarian dan mengembalikan seluruh katalog buku.
  void clearSearch() {
    searchController.clear();
    context.read<CatalogState>().clearSearch();
    setState(() {});
  }

  // Berpindah ke halaman detail buku sambil mengirim objek Book.
  void openDetail(Book book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDetailPage(book: book),
      ),
    );
  }

  // Berpindah ke tab Riwayat Bacaan agar navigation bar tetap terlihat.
  void openAllReadingHistory() {
    if (widget.onOpenReadingHistory != null) {
      widget.onOpenReadingHistory!();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ReadingListPage(),
      ),
    );
  }

  // Menambah atau menghapus buku dari Daftar Bacaan melalui tombol bookmark.
  void toggleBookmark(Book book, bool isSaved) {
    final readingList = context.read<ReadingListState>();
    if (isSaved) {
      readingList.removeBook(book.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${book.title} dihapus dari Daftar Bacaan.'),
        ),
      );
    } else {
      readingList.saveBook(book, ReadingStatus.inginDibaca);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${book.title} disimpan ke Riwayat Bacaan (Ingin Dibaca).',
          ),
        ),
      );
    }
  }

  // Menentukan kategori buku secara sederhana berdasarkan kata kunci judul.
  String getBookCategory(Book book) {
    final lowerTitle = book.title.toLowerCase();
    if (lowerTitle.contains('basis data') || lowerTitle.contains('sql')) {
      return 'Basis Data';
    }
    if (lowerTitle.contains('rekayasa') ||
        lowerTitle.contains('clean code') ||
        lowerTitle.contains('rpl')) {
      return 'RPL';
    }
    if (lowerTitle.contains('jaringan') || lowerTitle.contains('network')) {
      return 'Jaringan';
    }
    return 'Informatika';
  }

  Color getCategoryBgColor(String category, bool isDark) {
    switch (category) {
      case 'Basis Data':
        return AppColors.lavenderBlush;
      case 'RPL':
        return AppColors.peachCoral;
      case 'Jaringan':
        return AppColors.mintGreen;
      default:
        return AppColors.skyBlue;
    }
  }

  Color getCategoryTextColor(String category, bool isDark) {
    switch (category) {
      case 'Basis Data':
        return AppColors.onLavenderBlush;
      case 'RPL':
        return AppColors.onPeachCoral;
      case 'Jaringan':
        return AppColors.onMintGreen;
      default:
        return AppColors.onSkyBlue;
    }
  }

  // Nilai progres sederhana berdasarkan status bacaan untuk LinearProgressIndicator.
  double getReadingProgress(String status) {
    if (status == ReadingStatus.selesai) {
      return 1.0;
    }
    if (status == ReadingStatus.sedangDibaca) {
      return 0.64;
    }
    return 0.15;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isGrid = context.select<ThemeState, bool>((s) => s.isGridView);

    final backgroundColor =
        isDark ? AppColors.darkBackground : AppColors.background;
    final cardColor =
        isDark ? AppColors.darkCardBackground : AppColors.cardBackground;
    final tabBgColor =
        isDark ? AppColors.darkTabBackground : AppColors.tabBackground;
    final tabActiveColor =
        isDark ? AppColors.darkTabActive : AppColors.primaryContainer;
    final tabActiveTextColor =
        isDark ? AppColors.darkTabActiveText : AppColors.onPrimaryContainer;
    final buttonBgColor = isDark
        ? AppColors.darkSurfaceContainerHigh
        : AppColors.surfaceContainerHigh;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;
    final errorColor = isDark ? AppColors.darkError : AppColors.error;
    final lastSeenNotificationAt = context.select<ThemeState, DateTime>(
      (s) => s.lastSeenNotificationAt,
    );
    final clearedNotificationsAt = context.select<ThemeState, DateTime?>(
      (s) => s.clearedNotificationsAt,
    );
    final readingItems = context.watch<ReadingListState>().allItems;
    final reviews = context.watch<ReviewState>().reviews;
    final pushMessages = context.watch<MessagingService>().receivedMessages;
    final hasUnreadNotification = NotificationPage.hasUnread(
      lastSeenAt: lastSeenNotificationAt,
      readingItems: readingItems,
      reviews: reviews,
      pushMessages: pushMessages,
      clearedAt: clearedNotificationsAt,
    );
    final textColor = isDark ? AppColors.darkText : AppColors.text;
    final secondaryTextColor =
        isDark ? AppColors.darkSecondaryText : AppColors.secondaryText;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;
    const statusBgColor = AppColors.butterYellow;
    const statusTextColor = AppColors.onButterYellow;
    final chipActiveBgColor =
        isDark ? AppColors.darkPrimary : AppColors.primaryContainer;
    final chipActiveTextColor =
        isDark ? AppColors.darkOnPrimary : AppColors.onPrimaryContainer;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header Atas: Logo BukuKampus, Tema, Notifikasi, Logo ITH
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          padding: const EdgeInsets.all(1),
                          child: Image.asset(
                            'assets/images/Logo-BukuKampus.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'BukuKampus',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Tombol ubah tema terang/gelap
                  Material(
                    color: buttonBgColor,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        context.read<ThemeState>().setDarkMode(!isDark);
                      },
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(
                          isDark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          size: 20,
                          color: textColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Tombol notifikasi dengan titik indikator memakai Stack + Positioned
                  Material(
                    color: buttonBgColor,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NotificationPage(),
                          ),
                        );
                      },
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              Icons.notifications_outlined,
                              size: 20,
                              color: textColor,
                            ),
                            if (hasUnreadNotification)
                              Positioned(
                                top: 9,
                                right: 10,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: errorColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Logo kampus ITHbulat.png berbentuk lingkaran memakai CircleAvatar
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

              // 2. Kolom Pencarian berbentuk kapsul (pill)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
                decoration: BoxDecoration(
                  color: tabBgColor,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: secondaryTextColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        key: const Key('catalog_search_field'),
                        controller: searchController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (value) => runSearch(),
                        onChanged: (value) => setState(() {}),
                        style: TextStyle(fontSize: 14, color: textColor),
                        decoration: InputDecoration(
                          hintText: 'Cari judul buku, penulis, atau topik...',
                          hintStyle: TextStyle(
                            fontSize: 14,
                            color: secondaryTextColor,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    if (searchController.text.isNotEmpty)
                      IconButton(
                        tooltip: 'Bersihkan pencarian',
                        visualDensity: VisualDensity.compact,
                        onPressed: clearSearch,
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: secondaryTextColor,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 3. Riwayat Pencarian ("Terakhir:")
              Consumer<ThemeState>(
                builder: (context, themeState, child) {
                  if (themeState.searchHistory.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Row(
                    children: [
                      Text(
                        'Terakhir:',
                        style: TextStyle(
                          fontSize: 12,
                          color: secondaryTextColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 32,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: themeState.searchHistory.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final keyword = themeState.searchHistory[index];
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: tabBgColor,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onTap: () => runSearch(keyword),
                                      child: Text(
                                        keyword,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: textColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    InkWell(
                                      onTap: () {
                                        context
                                            .read<ThemeState>()
                                            .removeSearchHistory(keyword);
                                      },
                                      child: Icon(
                                        Icons.close_rounded,
                                        size: 14,
                                        color: secondaryTextColor,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),

              // 4. Bagian "Lanjutkan Bacaan" (tanpa gambar sampul buku)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Lanjutkan Bacaan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: tabBgColor,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: openAllReadingHistory,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Text(
                          'Lihat semua riwayat →',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: secondaryTextColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Consumer<ReadingListState>(
                builder: (context, readingState, child) {
                  final sedangDibaca = readingState.allItems
                      .where(
                        (item) => item.status == ReadingStatus.sedangDibaca,
                      )
                      .toList();
                  final previewItems = sedangDibaca.isNotEmpty
                      ? sedangDibaca
                      : readingState.allItems;

                  if (previewItems.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: borderColor),
                      ),
                      child: Text(
                        'Belum ada buku dalam daftar bacaan.',
                        style: TextStyle(
                          fontSize: 13,
                          color: secondaryTextColor,
                        ),
                      ),
                    );
                  }

                  return SizedBox(
                    height: 148,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: previewItems.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final item = previewItems[index];
                        final progress = getReadingProgress(item.status);
                        return SizedBox(
                          width: 248,
                          child: Material(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(20),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => openDetail(item.toBook()),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: borderColor),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusBgColor,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            ReadingStatus.labelOf(item.status),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: statusTextColor,
                                            ),
                                          ),
                                        ),
                                        const Spacer(),
                                        if (item.publishYear != null)
                                          Text(
                                            '${item.publishYear}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: secondaryTextColor,
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: textColor,
                                        height: 1.25,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.author,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: secondaryTextColor,
                                      ),
                                    ),
                                    const Spacer(),
                                    LinearProgressIndicator(
                                      value: progress,
                                      minHeight: 6,
                                      backgroundColor: buttonBgColor,
                                      color: primaryColor,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // 5. Header "Katalog Referensi" dan tombol ganti tampilan List / Grid
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Katalog Referensi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: tabBgColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Material(
                          color: !isGrid ? tabActiveColor : Colors.transparent,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              context.read<ThemeState>().setGridView(false);
                            },
                            child: SizedBox(
                              width: 34,
                              height: 34,
                              child: Icon(
                                Icons.view_list_rounded,
                                size: 18,
                                color: !isGrid
                                    ? tabActiveTextColor
                                    : secondaryTextColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Material(
                          color: isGrid ? tabActiveColor : Colors.transparent,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              context.read<ThemeState>().setGridView(true);
                            },
                            child: SizedBox(
                              width: 34,
                              height: 34,
                              child: Icon(
                                Icons.grid_view_rounded,
                                size: 18,
                                color: isGrid
                                    ? tabActiveTextColor
                                    : secondaryTextColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 6. Filter Kategori (Chips Horizontal)
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final isActive = selectedCategory == category;
                    return Material(
                      color: isActive ? chipActiveBgColor : cardColor,
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          setState(() {
                            selectedCategory = category;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: isActive
                                ? null
                                : Border.all(color: borderColor),
                          ),
                          child: Text(
                            category,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isActive
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isActive
                                  ? chipActiveTextColor
                                  : secondaryTextColor,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),

              // 7. Daftar Buku Katalog (Mode List / Grid, tanpa gambar sampul)
              Consumer2<CatalogState, ReadingListState>(
                builder: (context, catalog, readingState, child) {
                  return FutureBuilder<List<Book>>(
                    future: catalog.searchFuture,
                    initialData: catalog.books,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 32,
                            horizontal: 24,
                          ),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            children: [
                              CircularProgressIndicator(color: primaryColor),
                              const SizedBox(height: 14),
                              Text(
                                'Mencari buku di Open Library...',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: secondaryTextColor,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      if (catalog.searchFuture != null && snapshot.hasError) {
                        final errorMessage = snapshot.error
                            .toString()
                            .replaceFirst('Exception: ', '');
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.wifi_off_rounded,
                                size: 44,
                                color: secondaryTextColor,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                errorMessage,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: secondaryTextColor,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: [
                                  ElevatedButton(
                                    onPressed: () => runSearch(catalog.query),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryColor,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Coba Lagi'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      selectedCategory = 'Semua';
                                      clearSearch();
                                    },
                                    child: Text(
                                      'Kembali ke Katalog',
                                      style: TextStyle(
                                        color: primaryColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }

                      final sourceBooks = catalog.searchFuture == null
                          ? catalog.books
                          : (snapshot.data ?? catalog.books);
                      final filteredBooks = selectedCategory == 'Semua'
                          ? sourceBooks
                          : sourceBooks
                              .where(
                                (book) =>
                                    getBookCategory(book) == selectedCategory,
                              )
                              .toList();

                      final showCacheBanner =
                          catalog.isFromCache && catalog.cacheNotice != null;

                      Widget content;
                      if (filteredBooks.isEmpty) {
                        content = Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 44,
                                color: secondaryTextColor,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Buku tidak ditemukan untuk filter atau pencarian ini.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: secondaryTextColor,
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () {
                                  selectedCategory = 'Semua';
                                  clearSearch();
                                },
                                child: Text(
                                  'Reset Pencarian & Filter',
                                  style: TextStyle(
                                    color: primaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      } else if (isGrid) {
                        content = GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredBooks.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.98,
                          ),
                          itemBuilder: (context, index) {
                            final book = filteredBooks[index];
                            final category = getBookCategory(book);
                            final isSaved =
                                readingState.findByBookId(book.id) != null;
                            return _BookGridCard(
                              book: book,
                              category: category,
                              categoryBgColor:
                                  getCategoryBgColor(category, isDark),
                              categoryTextColor:
                                  getCategoryTextColor(category, isDark),
                              cardColor: cardColor,
                              borderColor: borderColor,
                              textColor: textColor,
                              secondaryTextColor: secondaryTextColor,
                              primaryColor: primaryColor,
                              isSaved: isSaved,
                              onTap: () => openDetail(book),
                              onBookmarkTap: () =>
                                  toggleBookmark(book, isSaved),
                            );
                          },
                        );
                      } else {
                        content = ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredBooks.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final book = filteredBooks[index];
                            final category = getBookCategory(book);
                            final isSaved =
                                readingState.findByBookId(book.id) != null;
                            return _BookListCard(
                              book: book,
                              category: category,
                              categoryBgColor:
                                  getCategoryBgColor(category, isDark),
                              categoryTextColor:
                                  getCategoryTextColor(category, isDark),
                              cardColor: cardColor,
                              borderColor: borderColor,
                              textColor: textColor,
                              secondaryTextColor: secondaryTextColor,
                              primaryColor: primaryColor,
                              isSaved: isSaved,
                              onTap: () => openDetail(book),
                              onBookmarkTap: () =>
                                  toggleBookmark(book, isSaved),
                            );
                          },
                        );
                      }

                      if (!showCacheBanner) return content;

                      return Column(
                        children: [
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.offline_pin_outlined,
                                  size: 18,
                                  color: primaryColor,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    catalog.cacheNotice!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: secondaryTextColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          content,
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Kartu buku untuk tampilan List (tanpa gambar sampul).
class _BookListCard extends StatelessWidget {
  const _BookListCard({
    required this.book,
    required this.category,
    required this.categoryBgColor,
    required this.categoryTextColor,
    required this.cardColor,
    required this.borderColor,
    required this.textColor,
    required this.secondaryTextColor,
    required this.primaryColor,
    required this.isSaved,
    required this.onTap,
    required this.onBookmarkTap,
  });

  final Book book;
  final String category;
  final Color categoryBgColor;
  final Color categoryTextColor;
  final Color cardColor;
  final Color borderColor;
  final Color textColor;
  final Color secondaryTextColor;
  final Color primaryColor;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onBookmarkTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: categoryBgColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        category,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: categoryTextColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: secondaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${book.publishYear ?? '-'} • Katalog Buku',
                      style: TextStyle(
                        fontSize: 12,
                        color: secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip:
                    isSaved ? 'Hapus dari Daftar Bacaan' : 'Simpan ke Bacaan',
                onPressed: onBookmarkTap,
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_add_outlined,
                  color: isSaved ? primaryColor : secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Kartu buku untuk tampilan Grid (tanpa gambar sampul).
class _BookGridCard extends StatelessWidget {
  const _BookGridCard({
    required this.book,
    required this.category,
    required this.categoryBgColor,
    required this.categoryTextColor,
    required this.cardColor,
    required this.borderColor,
    required this.textColor,
    required this.secondaryTextColor,
    required this.primaryColor,
    required this.isSaved,
    required this.onTap,
    required this.onBookmarkTap,
  });

  final Book book;
  final String category;
  final Color categoryBgColor;
  final Color categoryTextColor;
  final Color cardColor;
  final Color borderColor;
  final Color textColor;
  final Color secondaryTextColor;
  final Color primaryColor;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onBookmarkTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: categoryBgColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: categoryTextColor,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: onBookmarkTap,
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Icon(
                        isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_add_outlined,
                        size: 20,
                        color: isSaved ? primaryColor : secondaryTextColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                book.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                  height: 1.25,
                ),
              ),
              const Spacer(),
              Text(
                book.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: secondaryTextColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${book.publishYear ?? '-'} • Katalog Buku',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../state/catalog_state.dart';
import '../state/review_state.dart';
import '../utils/app_colors.dart';
import 'review_detail_pages.dart';

/// Tab 3 (atau dibuka dari Detail Buku / Bacaanku): Halaman tulis ulasan pribadi.
class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key, this.initialBook});

  final Book? initialBook;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController contentController = TextEditingController();

  final List<String> chapterOptions = const [
    'Bab 1 • Pengantar',
    'Bab 2 • Konsep Dasar',
    'Bab 3 • Navigasi & Rekursi',
    'Bab 4 • Struktur Data Dasar',
    'Bab 5 • Graf & Algoritma',
    'Bab 6 • Rangkuman Akhir',
  ];

  String? selectedBookId;
  late String selectedChapter;

  @override
  void initState() {
    super.initState();
    selectedBookId = widget.initialBook?.id;
    selectedChapter = chapterOptions[3];
  }

  @override
  void dispose() {
    contentController.dispose();
    super.dispose();
  }

  // Mengambil daftar pilihan buku dari CatalogState + buku awal jika ada.
  List<Book> getBookOptions(List<Book> catalogBooks) {
    final options = List<Book>.of(catalogBooks);
    final initial = widget.initialBook;
    if (initial != null && !options.any((b) => b.id == initial.id)) {
      options.insert(0, initial);
    }
    return options;
  }

  // Menyimpan ulasan baru ke ReviewState beserta label bab di bagian awal isi.
  void submitReview(List<Book> bookOptions) {
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (bookOptions.isEmpty) return;

    final chosenBook = bookOptions.firstWhere(
      (b) => b.id == selectedBookId,
      orElse: () => bookOptions.first,
    );

    final rawContent = contentController.text.trim();
    final fullContent = '[$selectedChapter]\n$rawContent';

    context.read<ReviewState>().addReview(
          bookId: chosenBook.id,
          bookTitle: chosenBook.title,
          content: fullContent,
        );

    contentController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ulasan pribadi berhasil disimpan.')),
    );
  }

  // Berpindah ke halaman Semua Ulasan (review_detail_page.dart).
  void openAllReviews() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ReviewDetailPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final catalogBooks = context.watch<CatalogState>().books;
    final bookOptions = getBookOptions(catalogBooks);

    final activeBookId = (selectedBookId != null &&
            bookOptions.any((b) => b.id == selectedBookId))
        ? selectedBookId!
        : (bookOptions.isNotEmpty ? bookOptions.first.id : null);

    final backgroundColor =
        isDark ? AppColors.darkBackground : AppColors.background;
    final cardColor =
        isDark ? AppColors.darkCardBackground : AppColors.cardBackground;
    final inputBgColor = isDark ? AppColors.darkTabBackground : Colors.white;
    final tabActiveColor =
        isDark ? AppColors.darkTabActive : AppColors.primaryContainer;
    final tabActiveTextColor =
        isDark ? AppColors.darkTabActiveText : AppColors.onPrimaryContainer;
    final buttonBgColor = isDark
        ? AppColors.darkSurfaceContainerHigh
        : AppColors.surfaceContainerHigh;
    final syncColor = isDark ? AppColors.darkSyncGreen : AppColors.syncGreen;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;
    final onPrimaryColor =
        isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final textColor = isDark ? AppColors.darkText : AppColors.text;
    final secondaryTextColor =
        isDark ? AppColors.darkSecondaryText : AppColors.secondaryText;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    final canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Header Atas: Ikon Ulasan, Subtitle, Tema, Notifikasi, Logo ITH
              Row(
                children: [
                  if (canPop)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: IconButton(
                        tooltip: 'Kembali',
                        onPressed: () => Navigator.pop(context),
                        style: IconButton.styleFrom(
                          backgroundColor: buttonBgColor,
                          foregroundColor: textColor,
                          minimumSize: const Size(38, 38),
                          padding: EdgeInsets.zero,
                        ),
                        icon: const Icon(Icons.arrow_back_rounded, size: 20),
                      ),
                    ),
                  Expanded(
                    child: Row(
                      children: [
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ulasan Buku',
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
                  // Tombol notifikasi memakai Badge (Modul 2-12)
                  IconButton(
                    tooltip: 'Notifikasi',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Belum ada notifikasi pengingat membaca.',
                          ),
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
                      smallSize: 8,
                      backgroundColor: primaryColor,
                      child: const Icon(
                        Icons.notifications_outlined,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Logo kampus ITHbulat.png memakai CircleAvatar (Modul 2-12)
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
              const SizedBox(height: 64),

              // 2. Judul Bagian "Tulis Ulasan"
              Text(
                'Tulis Ulasan',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 12),

              // 3. Kartu Form Tulis Ulasan
              Card(
                color: cardColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: borderColor),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pilih buku',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          key: const Key('review_title_field'),
                          initialValue: activeBookId,
                          isExpanded: true,
                          dropdownColor: cardColor,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            color: textColor,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: inputBgColor,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: borderColor),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: borderColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: primaryColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                          items: bookOptions
                              .map(
                                (book) => DropdownMenuItem<String>(
                                  value: book.id,
                                  child: Text(
                                    book.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedBookId = value;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Judul buku wajib dipilih';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        Text(
                          'Pilih bab ulasan',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: selectedChapter,
                          isExpanded: true,
                          dropdownColor: cardColor,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            color: textColor,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: inputBgColor,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: borderColor),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: borderColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: primaryColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                          items: chapterOptions
                              .map(
                                (chapter) => DropdownMenuItem<String>(
                                  value: chapter,
                                  child: Text(
                                    chapter,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              selectedChapter = value;
                            });
                          },
                        ),
                        const SizedBox(height: 12),

                        Text(
                          'Tulis rangkuman atau ulasan',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          key: const Key('review_content_field'),
                          controller: contentController,
                          maxLines: 3,
                          style: TextStyle(fontSize: 14, color: textColor),
                          decoration: InputDecoration(
                            hintText:
                                'Catat poin penting bab atau ulasan pribadimu...',
                            hintStyle: TextStyle(
                              fontSize: 13,
                              color: secondaryTextColor,
                            ),
                            filled: true,
                            fillColor: inputBgColor,
                            contentPadding: const EdgeInsets.all(14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: borderColor),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: borderColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: primaryColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                          validator: (value) {
                            if ((value?.trim() ?? '').isEmpty) {
                              return 'Isi ulasan wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            key: const Key('review_submit_button'),
                            onPressed: () => submitReview(bookOptions),
                            style: TextButton.styleFrom(
                              backgroundColor: tabActiveColor,
                              foregroundColor: tabActiveTextColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            icon: const Icon(Icons.send_rounded, size: 16),
                            label: const Text(
                              'Simpan Ulasan',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // 4. Tombol "Lihat Semua Ulasan" -> ke ReviewDetailPage
              FilledButton(
                key: const Key('review_see_all_button'),
                onPressed: openAllReviews,
                style: FilledButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: onPrimaryColor,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: const Text(
                  'Lihat Semua Ulasan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

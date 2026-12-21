import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/reading_item.dart';
import '../state/reading_list_state.dart';
import '../state/theme_state.dart';
import '../utils/app_colors.dart';
import 'write_review_page.dart';

/// Halaman baca buku yang disesuaikan dengan tampilan Stitch dan modul 2-12.
class ReadBookPage extends StatefulWidget {
  const ReadBookPage({super.key, required this.book});

  final Book book;

  @override
  State<ReadBookPage> createState() => _ReadBookPageState();
}

class _ReadBookPageState extends State<ReadBookPage> {
  final ScrollController scrollController = ScrollController();

  // Daftar 5 bab sesuai data tampilan Google Stitch.
  final List<_BookChapter> chapters = const [
    _BookChapter(
      shortLabel: 'Bab 1',
      dropdownLabel: 'Bab 1 · Pengantar Algoritma',
      reviewLabel: 'Bab 1 • Pengantar Algoritma',
      eyebrow: 'Bab 1 · Halaman 12',
      title: 'Pengantar Algoritma & Pemrograman',
      pageText: 'Hal. 12 dari 128 · 9%',
      bottomIndicator: 'Bab 1 · 12/128',
      progress: 0.10,
      paragraphs: [
        'Algoritma adalah urutan langkah logis yang disusun secara sistematis untuk menyelesaikan suatu masalah komputasi. Setiap langkah harus jelas, terukur, dan dapat dijalankan dalam waktu terbatas.',
        'Sebelum menulis kode program, mahasiswa dianjurkan merancang alur penyelesaian terlebih dahulu menggunakan pseudocode atau diagram alir agar logika mudah ditelusuri.',
      ],
      summary:
          'Algoritma yang baik bersifat benar (menghasilkan keluaran sesuai), jelas (tidak ambigu), dan berhenti setelah jumlah langkah yang terbatas.',
      closingParagraph:
          'Pemahaman dasar algoritma akan membantu kita memilih struktur data dan strategi penyelesaian yang tepat pada bab-bab berikutnya.',
    ),
    _BookChapter(
      shortLabel: 'Bab 2',
      dropdownLabel: 'Bab 2 · Kompleksitas Waktu',
      reviewLabel: 'Bab 2 • Kompleksitas Waktu',
      eyebrow: 'Bab 2 · Halaman 34',
      title: 'Analisis Kompleksitas Waktu (Big-O)',
      pageText: 'Hal. 34 dari 128 · 27%',
      bottomIndicator: 'Bab 2 · 34/128',
      progress: 0.27,
      paragraphs: [
        'Kompleksitas waktu mengukur bagaimana jumlah operasi suatu algoritma bertambah seiring membesarnya ukuran masukan. Notasi Big-O digunakan untuk menggambarkan batas atas pertumbuhan tersebut.',
        'Algoritma dengan kompleksitas O(1) atau O(log n) jauh lebih efisien untuk data berskala besar dibandingkan O(n²) yang biasanya muncul pada perulangan bersarang.',
      ],
      summary:
          'Gunakan notasi Big-O untuk membandingkan efisiensi dua algoritma secara objektif tanpa bergantung pada kecepatan perangkat keras.',
      closingParagraph:
          'Dengan menganalisis kompleksitas sejak tahap perancangan, kita dapat menghindari hambatan performa ketika aplikasi mulai menangani data dalam jumlah besar.',
    ),
    _BookChapter(
      shortLabel: 'Bab 3',
      dropdownLabel: 'Bab 3 · Rekursi & Divide and Conquer',
      reviewLabel: 'Bab 3 • Rekursi & Divide and Conquer',
      eyebrow: 'Bab 3 · Halaman 58',
      title: 'Rekursi & Divide and Conquer',
      pageText: 'Hal. 58 dari 128 · 45%',
      bottomIndicator: 'Bab 3 · 58/128',
      progress: 0.45,
      paragraphs: [
        'Rekursi terjadi ketika sebuah fungsi memanggil dirinya sendiri untuk menyelesaikan sub-masalah yang lebih kecil. Setiap fungsi rekursif wajib memiliki base case agar pemanggilan dapat berhenti.',
        'Strategi Divide and Conquer memecah masalah besar menjadi beberapa bagian kecil, menyelesaikan masing-masing bagian, lalu menggabungkan hasilnya seperti pada Merge Sort dan Binary Search.',
      ],
      summary:
          'Pastikan setiap fungsi rekursif memiliki kondisi berhenti (base case) dan setiap pemanggilan bergerak mendekati kondisi tersebut.',
      closingParagraph:
          'Penerapan rekursi yang tepat membuat solusi terlihat ringkas dan mudah dibaca, terutama saat mengolah struktur data bercabang seperti pohon dan graf.',
    ),
    _BookChapter(
      shortLabel: 'Bab 4',
      dropdownLabel: 'Bab 4 · Struktur Data Dasar',
      reviewLabel: 'Bab 4 • Struktur Data Dasar',
      eyebrow: 'Bab 4 · Halaman 82',
      title: 'Struktur Data Dasar:\nStack dan Queue',
      pageText: 'Hal. 82 dari 128 · 64%',
      bottomIndicator: 'Bab 4 · 82/128',
      progress: 0.64,
      paragraphs: [
        'Dalam perancangan algoritma yang efisien, pemilihan struktur data menentukan seberapa cepat operasi penyisipan, pencarian, dan penghapusan dapat dijalankan. Dua struktur data linear yang paling mendasar adalah tumpukan (Stack) dan antrean (Queue).',
        'Stack bekerja dengan prinsip LIFO (Last-In, First-Out), di mana elemen yang terakhir dimasukkan ke dalam tumpukan akan menjadi elemen pertama yang dikeluarkan. Operasi utamanya meliputi push untuk menambah data di puncak tumpukan dan pop untuk mengambil data teratas.',
      ],
      summary:
          'Gunakan Stack untuk fitur undo/redo atau pelacakan pemanggilan fungsi rekursif, dan gunakan Queue (FIFO) untuk penjadwalan tugas serta penelusuran graf berbasis BFS.',
      closingParagraph:
          'Sebaliknya, Queue menerapkan prinsip FIFO (First-In, First-Out). Elemen baru selalu masuk melalui bagian belakang (rear) dengan operasi enqueue, sedangkan pengeluaran elemen dilakukan dari bagian depan (front) melalui operasi dequeue.',
    ),
    _BookChapter(
      shortLabel: 'Bab 5',
      dropdownLabel: 'Bab 5 · Graf & Pohon',
      reviewLabel: 'Bab 5 • Graf & Pohon',
      eyebrow: 'Bab 5 · Halaman 106',
      title: 'Graf, BFS, DFS, dan Pohon Rentang',
      pageText: 'Hal. 106 dari 128 · 83%',
      bottomIndicator: 'Bab 5 · 106/128',
      progress: 0.83,
      paragraphs: [
        'Pohon (Tree) adalah struktur data hierarkis yang terdiri atas simpul akar (root) dan simpul anak (child). Sementara itu, graf (Graph) lebih umum karena memungkinkan hubungan bebas antar simpul melalui sisi (edge).',
        'Dua teknik penelusuran graf yang paling sering digunakan adalah Breadth-First Search (BFS) yang memanfaatkan Queue dan Depth-First Search (DFS) yang memanfaatkan Stack atau rekursi.',
      ],
      summary:
          'Pilih BFS untuk mencari lintasan terpendek pada graf tak berbobot, dan gunakan DFS saat ingin menelusuri seluruh jalur hingga kedalaman tertentu.',
      closingParagraph:
          'Graf dan pohon banyak dipakai pada aplikasi nyata seperti pemetaan rute, sistem file, hingga struktur widget pada pengembangan aplikasi mobile.',
    ),
  ];

  // Default membuka Bab 4 sesuai tampilan desain.
  int currentChapterIndex = 3;
  // Pilihan ukuran teks: 14 (A-), 16 (Normal), 18 (A+).
  double selectedFontSize = 16;

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  // Mengubah bab aktif lalu menggulir bacaan kembali ke atas.
  void selectChapter(int index) {
    setState(() {
      currentChapterIndex = index;
    });
    if (scrollController.hasClients) {
      scrollController.jumpTo(0);
    }
  }

  void goToPreviousChapter() {
    if (currentChapterIndex > 0) {
      selectChapter(currentChapterIndex - 1);
    }
  }

  void goToNextChapter() {
    if (currentChapterIndex < chapters.length - 1) {
      selectChapter(currentChapterIndex + 1);
    }
  }

  // Menambah atau menghapus buku dari daftar bacaan melalui tombol bookmark.
  void toggleBookmark(bool isBookmarked) {
    final readingState = context.read<ReadingListState>();
    if (isBookmarked) {
      readingState.removeBook(widget.book.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanda buku dihapus dari daftar bacaan.')),
      );
    } else {
      readingState.saveBook(widget.book, ReadingStatus.sedangDibaca);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Buku ditandai ke daftar bacaan.')),
      );
    }
  }

  // Berpindah ke halaman Tulis Ulasan sambil membawa data buku dan bab aktif.
  void openWriteReviewPage(_BookChapter chapter) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WriteReviewPage(
          initialBook: widget.book,
          initialChapter: chapter.reviewLabel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeState = context.watch<ThemeState>();
    final savedItem = context.select<ReadingListState, ReadingItem?>(
      (state) => state.findByBookId(widget.book.id),
    );
    final isBookmarked = savedItem != null;
    final chapter = chapters[currentChapterIndex];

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
    final statusBgColor =
        isDark ? AppColors.darkButterYellow : AppColors.butterYellow;
    final statusTextColor =
        isDark ? AppColors.darkOnButterYellow : AppColors.onButterYellow;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.primary;
    final onPrimaryColor =
        isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final textColor = isDark ? AppColors.darkText : AppColors.text;
    final secondaryTextColor =
        isDark ? AppColors.darkSecondaryText : AppColors.secondaryText;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    final hasPrevious = currentChapterIndex > 0;
    final hasNext = currentChapterIndex < chapters.length - 1;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 1. Header Atas: Kembali, Judul & Penulis, Bookmark, Tema Terang/Gelap
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: backgroundColor,
                border: Border(bottom: BorderSide(color: borderColor)),
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Kembali ke detail buku',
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.book.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                        Text(
                          widget.book.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    key: const Key('read_bookmark_button'),
                    tooltip: isBookmarked
                        ? 'Hapus tanda buku'
                        : 'Tandai buku ke daftar bacaan',
                    onPressed: () => toggleBookmark(isBookmarked),
                    style: IconButton.styleFrom(
                      backgroundColor:
                          isBookmarked ? tabActiveColor : buttonBgColor,
                      foregroundColor:
                          isBookmarked ? tabActiveTextColor : textColor,
                      minimumSize: const Size(40, 40),
                      padding: EdgeInsets.zero,
                    ),
                    icon: Icon(
                      isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    key: const Key('read_theme_toggle_button'),
                    tooltip: 'Ubah tema terang atau gelap',
                    onPressed: () =>
                        themeState.setDarkMode(!themeState.isDarkMode),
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
                ],
              ),
            ),

            // 2. Isi Halaman Baca Buku (Scrollable)
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  // Kartu Kontrol: Daftar Bab & Ukuran Teks
                  Card(
                    color: cardColor,
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: borderColor),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Daftar Bab',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: secondaryTextColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<int>(
                            key: ValueKey(currentChapterIndex),
                            initialValue: currentChapterIndex,
                            isExpanded: true,
                            dropdownColor: cardColor,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: backgroundColor,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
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
                            items: List.generate(
                              chapters.length,
                              (index) => DropdownMenuItem<int>(
                                value: index,
                                child: Text(
                                  chapters[index].dropdownLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            onChanged: (value) {
                              if (value == null) return;
                              selectChapter(value);
                            },
                          ),
                          const SizedBox(height: 12),

                          // Kontrol Ukuran Teks (A-, Normal, A+)
                          Row(
                            children: [
                              Icon(
                                Icons.format_size_rounded,
                                size: 18,
                                color: primaryColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Ukuran Teks',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: secondaryTextColor,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: tabBgColor,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _FontSizeOption(
                                      label: 'A-',
                                      selected: selectedFontSize == 14,
                                      activeBgColor: tabActiveColor,
                                      activeTextColor: tabActiveTextColor,
                                      inactiveTextColor: secondaryTextColor,
                                      onPressed: () {
                                        setState(() {
                                          selectedFontSize = 14;
                                        });
                                      },
                                    ),
                                    _FontSizeOption(
                                      label: 'Normal',
                                      selected: selectedFontSize == 16,
                                      activeBgColor: tabActiveColor,
                                      activeTextColor: tabActiveTextColor,
                                      inactiveTextColor: secondaryTextColor,
                                      onPressed: () {
                                        setState(() {
                                          selectedFontSize = 16;
                                        });
                                      },
                                    ),
                                    _FontSizeOption(
                                      label: 'A+',
                                      selected: selectedFontSize == 18,
                                      activeBgColor: tabActiveColor,
                                      activeTextColor: tabActiveTextColor,
                                      inactiveTextColor: secondaryTextColor,
                                      onPressed: () {
                                        setState(() {
                                          selectedFontSize = 18;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Status Bacaan & Progress Bar
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusBgColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Sedang Dibaca',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: statusTextColor,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        chapter.pageText,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: chapter.progress,
                    minHeight: 8,
                    backgroundColor: buttonBgColor,
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 20),

                  // 4. Konten Teks Bab Buku
                  Text(
                    chapter.eyebrow,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    chapter.title,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...chapter.paragraphs.map(
                    (paragraph) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Text(
                        paragraph,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: selectedFontSize,
                          color: textColor,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ),

                  // Kartu Ringkasan Konsep
                  Card(
                    color: cardColor,
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: borderColor),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.lightbulb_rounded,
                                size: 18,
                                color: primaryColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Ringkasan Konsep',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            chapter.summary,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: selectedFontSize - 1,
                              color: secondaryTextColor,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  Text(
                    chapter.closingParagraph,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: selectedFontSize,
                      color: textColor,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 5. Tombol Tulis Ulasan Pada Bab Ini -> ke WriteReviewPage
                  FilledButton.icon(
                    key: const Key('read_write_review_button'),
                    onPressed: () => openWriteReviewPage(chapter),
                    style: FilledButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: onPrimaryColor,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    icon: const Icon(Icons.edit_note_rounded, size: 20),
                    label: const Text(
                      'Tulis Ulasan Pada Bab Ini',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // 6. Bar Navigasi Bab di Bagian Bawah
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: tabBgColor,
          border: Border(top: BorderSide(color: borderColor)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                TextButton.icon(
                  key: const Key('read_prev_chapter'),
                  onPressed: hasPrevious ? goToPreviousChapter : null,
                  style: TextButton.styleFrom(
                    backgroundColor: buttonBgColor,
                    foregroundColor: textColor,
                    disabledBackgroundColor: cardColor,
                    disabledForegroundColor: secondaryTextColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  icon: const Icon(Icons.chevron_left_rounded, size: 18),
                  label: Text(
                    hasPrevious
                        ? chapters[currentChapterIndex - 1].shortLabel
                        : 'Awal',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    chapter.bottomIndicator,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: secondaryTextColor,
                    ),
                  ),
                ),
                FilledButton(
                  key: const Key('read_next_chapter'),
                  onPressed: hasNext ? goToNextChapter : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: onPrimaryColor,
                    disabledBackgroundColor: cardColor,
                    disabledForegroundColor: secondaryTextColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        hasNext
                            ? chapters[currentChapterIndex + 1].shortLabel
                            : 'Akhir',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right_rounded, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Data sederhana untuk konten setiap bab pada halaman Baca Buku.
class _BookChapter {
  const _BookChapter({
    required this.shortLabel,
    required this.dropdownLabel,
    required this.reviewLabel,
    required this.eyebrow,
    required this.title,
    required this.pageText,
    required this.bottomIndicator,
    required this.progress,
    required this.paragraphs,
    required this.summary,
    required this.closingParagraph,
  });

  final String shortLabel;
  final String dropdownLabel;
  final String reviewLabel;
  final String eyebrow;
  final String title;
  final String pageText;
  final String bottomIndicator;
  final double progress;
  final List<String> paragraphs;
  final String summary;
  final String closingParagraph;
}

// Tombol pilihan ukuran teks (A-, Normal, A+).
class _FontSizeOption extends StatelessWidget {
  const _FontSizeOption({
    required this.label,
    required this.selected,
    required this.activeBgColor,
    required this.activeTextColor,
    required this.inactiveTextColor,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final Color activeBgColor;
  final Color activeTextColor;
  final Color inactiveTextColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: selected ? activeBgColor : Colors.transparent,
        foregroundColor: selected ? activeTextColor : inactiveTextColor,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}

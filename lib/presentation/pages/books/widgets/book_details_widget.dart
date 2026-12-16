part of '../books.dart';

// ═══════════════════════════════════════════════════════════════════════════
// BookDetails — professional book info page
// ═══════════════════════════════════════════════════════════════════════════

class BookDetails extends StatelessWidget {
  final Book book;
  final BookCollection bookInfo;
  final bool? isSixthBooks;
  final bool? isNinthBooks;

  BookDetails({
    super.key,
    required this.book,
    required this.bookInfo,
    this.isSixthBooks = false,
    this.isNinthBooks = false,
  });

  final booksCtrl = BooksController.instance;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LocalizationController>(
      builder: (_) {
        final isEn = Get.locale?.languageCode == 'en';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero header: cover + title + author ──────────────────────
            _BookHeader(
              book: book,
              bookInfo: bookInfo,
              booksCtrl: booksCtrl,
              isSixthBooks: isSixthBooks!,
              isNinthBooks: isNinthBooks!,
              isEn: isEn,
            ),

            const Gap(20),

            // ── About section ────────────────────────────────────────────
            _AboutSection(
              book: book,
              booksCtrl: booksCtrl,
              isEn: isEn,
            ),

            const Gap(16),
          ],
        );
      },
    );
  }
}

// ── Book Header Widget ───────────────────────────────────────────────────────

class _BookHeader extends StatelessWidget {
  final Book book;
  final BookCollection bookInfo;
  final BooksController booksCtrl;
  final bool isSixthBooks;
  final bool isNinthBooks;
  final bool isEn;

  const _BookHeader({
    required this.book,
    required this.bookInfo,
    required this.booksCtrl,
    required this.isSixthBooks,
    required this.isNinthBooks,
    required this.isEn,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.theme.colorScheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      decoration: BoxDecoration(
        color: cs.surface.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Faint watermark
          Positioned.fill(
            child: Opacity(
              opacity: 0.04,
              child: customSvg(
                SvgPath.svgHomeQuranLogo,
                height: Get.width * .6,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 24.0,
            ),
            child: Column(
              children: [
                // Book cover
                Hero(
                  tag: isSixthBooks
                      ? 'sixthBookCover-${book.bookNumber}'
                      : isNinthBooks
                          ? 'ninthBookCover-${book.bookNumber}'
                          : 'bookCover-${book.bookNumber}',
                  child: BookCoverWidget(
                    isInDetails: true,
                    book: book,
                  ),
                ),

                const Gap(20),

                // Full title
                Text(
                  book.localizedFullName,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: context.theme.primaryColorLight,
                    fontFamily: isEn ? null : 'kufi',
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                  textDirection: isEn ? TextDirection.ltr : TextDirection.rtl,
                ),

                const Gap(10),

                // Author chip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: cs.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Text(
                    book.localizedAuthor,
                    style: TextStyle(
                      fontSize: 13,
                      color: context.theme.primaryColorLight,
                      fontFamily: isEn ? null : 'kufi',
                      fontWeight: FontWeight.w600,
                    ),
                    textDirection:
                        isEn ? TextDirection.ltr : TextDirection.rtl,
                    textAlign: TextAlign.center,
                  ),
                ),

                const Gap(20),

                // Download / Delete button
                Obx(
                  () => booksCtrl.isBookDownloaded(book.bookNumber)
                      ? CustomButton(
                          onPressed: () async {
                            await booksCtrl.deleteBook(book.bookNumber);
                            booksCtrl.state.tocCache[book.bookNumber]!
                                .clear();
                          },
                          height: 44,
                          width: double.infinity,
                          title: 'delete',
                          backgroundColor: Colors.red.withValues(alpha: .7),
                          svgPath: SvgPath.svgHomeRemove,
                          isCustomSvgColor: true,
                          svgColor: cs.secondaryContainer,
                        )
                      : BookNotDownloaded(
                          booksCtrl: booksCtrl,
                          book: book,
                          bookInfo: bookInfo,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── About Section Widget ─────────────────────────────────────────────────────

class _AboutSection extends StatelessWidget {
  final Book book;
  final BooksController booksCtrl;
  final bool isEn;

  const _AboutSection({
    required this.book,
    required this.booksCtrl,
    required this.isEn,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.theme.colorScheme;
    final rawAbout = book.localizedAbout;

    // Parse structured fields from HTML regardless of locale
    final fields = _parseAboutFields(rawAbout, isEn: isEn);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: cs.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Gap(8),
              Text(
                'aboutBook'.tr,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: context.theme.primaryColorLight,
                  fontFamily: isEn ? null : 'kufi',
                ),
              ),
            ],
          ),
        ),

        const Gap(10),

        // Info card
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16.0),
          decoration: BoxDecoration(
            color: cs.surface.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: cs.primary.withValues(alpha: 0.12),
              width: 1,
            ),
          ),
          child: fields.isNotEmpty
              ? _buildStructuredInfo(context, fields, cs)
              : _buildPlainText(context, rawAbout, cs),
        ),
      ],
    );
  }

  // ── Structured key-value rows ─────────────────────────────────────────────

  Widget _buildStructuredInfo(
    BuildContext context,
    List<_BookAboutField> fields,
    ColorScheme cs,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < fields.length; i++) ...[
            _AboutInfoRow(
              field: fields[i],
              isEn: isEn,
              cs: cs,
            ),
            if (i < fields.length - 1)
              Divider(
                color: cs.primary.withValues(alpha: 0.10),
                height: 1,
                thickness: 1,
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildPlainText(
    BuildContext context,
    String rawText,
    ColorScheme cs,
  ) {
    final clean = _stripAllHtml(rawText);
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(
        clean,
        style: TextStyle(
          fontSize: 15,
          color: cs.inversePrimary,
          fontFamily: isEn ? null : 'naskh',
          height: 1.7,
        ),
        textDirection: isEn ? TextDirection.ltr : TextDirection.rtl,
        textAlign: TextAlign.justify,
      ),
    );
  }

  // ── HTML Parsing ──────────────────────────────────────────────────────────

  /// Parses the about HTML into labelled field pairs.
  /// Works for both Arabic HTML (with Arabic labels like الكتاب:) and
  /// translated English HTML (with English labels like Book:).
  List<_BookAboutField> _parseAboutFields(String html, {bool isEn = false}) {
    if (html.isEmpty) return [];

    // 1. Convert <br> → newline, strip all remaining tags, decode entities
    String text = html
        .replaceAll(RegExp(r'<br\s*/?>'), '\n')
        .replaceAll(RegExp(r'<hr[^>]*>'), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll(RegExp(r'&lt;'), '<')
        .replaceAll(RegExp(r'&gt;'), '>')
        .replaceAll(RegExp(r'&amp;'), '&')
        .replaceAll(RegExp(r'&nbsp;'), ' ')
        // remove square-bracket notes e.g. [ترقيم الكتاب موافق للمطبوع]
        .replaceAll(RegExp(r'\[.*?\]'), '')
        // collapse multiple spaces to one
        .replaceAll(RegExp(r' {2,}'), ' ')
        .trim();

    final List<_BookAboutField> fields = [];
    final labelMap = isEn ? _enLabelMap : _arLabelMap;

    // Skip lines that are headings or author-page references
    final skipPatterns = [
      'بطاقة الكتاب',
      'Book Card',
      'فهرس الموضوعات',
      'Table of Contents',
      'صفحة المؤلف',
      'Author page',
      'shamela.ws',
    ];

    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty && !skipPatterns.any(l.contains));

    for (final line in lines) {
      bool matched = false;

      // Try known label map first
      for (final entry in labelMap.entries) {
        if (line.startsWith(entry.key)) {
          final value = line.substring(entry.key.length).trim();
          if (value.isNotEmpty) {
            // Avoid duplicate labels
            if (!fields.any((f) => f.label == entry.value.label)) {
              fields.add(_BookAboutField(
                label: entry.value.label,
                value: value,
                icon: entry.value.icon,
              ));
            }
            matched = true;
            break;
          }
        }
      }

      // Fall back: any "Label: Value" line with a short label
      if (!matched && line.contains(':') && !line.contains('http')) {
        final colonIdx = line.indexOf(':');
        final label = line.substring(0, colonIdx).trim();
        final value = line.substring(colonIdx + 1).trim();
        if (label.length < 35 && label.isNotEmpty && value.isNotEmpty) {
          if (!fields.any((f) => f.label == label)) {
            fields.add(_BookAboutField(
              label: label,
              value: value,
              icon: Icons.info_outline_rounded,
            ));
          }
        }
      }
    }

    return fields;
  }

  /// Strips all HTML tags and returns plain text
  String _stripAllHtml(String html) {
    return html
        .replaceAll(RegExp(r'<br\s*/?>'), '\n')
        .replaceAll(RegExp(r'<hr[^>]*>'), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll(RegExp(r'&nbsp;'), ' ')
        .replaceAll(RegExp(r'&amp;'), '&')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();
  }

  // ── Label Maps ────────────────────────────────────────────────────────────

  static const _arLabelMap = <String, _BookLabelMeta>{
    'الكتاب:': _BookLabelMeta('الكتاب', Icons.menu_book_rounded),
    'Book:': _BookLabelMeta('Book', Icons.menu_book_rounded),
    'المؤلف:': _BookLabelMeta('المؤلف', Icons.person_rounded),
    'Author:': _BookLabelMeta('Author', Icons.person_rounded),
    'المحقق:': _BookLabelMeta('المحقق', Icons.edit_note_rounded),
    'Editor/Verifier:': _BookLabelMeta('Editor', Icons.edit_note_rounded),
    'Edited by:': _BookLabelMeta('Edited by', Icons.edit_note_rounded),
    'الناشر:': _BookLabelMeta('الناشر', Icons.business_rounded),
    'Publisher:': _BookLabelMeta('Publisher', Icons.business_rounded),
    'الطبعة:': _BookLabelMeta('الطبعة', Icons.format_list_numbered_rounded),
    'Edition:': _BookLabelMeta('Edition', Icons.format_list_numbered_rounded),
    'عدد الأجزاء:': _BookLabelMeta('عدد الأجزاء', Icons.layers_rounded),
    'Number of Volumes:': _BookLabelMeta('Volumes', Icons.layers_rounded),
    'عدد الصفحات:': _BookLabelMeta('عدد الصفحات', Icons.article_rounded),
    'Number of Pages:': _BookLabelMeta('Pages', Icons.article_rounded),
    'سنة النشر:': _BookLabelMeta('سنة النشر', Icons.calendar_today_rounded),
    'Year of Publication:': _BookLabelMeta('Year', Icons.calendar_today_rounded),
  };

  static const _enLabelMap = <String, _BookLabelMeta>{
    'Book:': _BookLabelMeta('Book', Icons.menu_book_rounded),
    'الكتاب:': _BookLabelMeta('Book', Icons.menu_book_rounded),
    'Author:': _BookLabelMeta('Author', Icons.person_rounded),
    'المؤلف:': _BookLabelMeta('Author', Icons.person_rounded),
    'Editor/Verifier:': _BookLabelMeta('Editor', Icons.edit_note_rounded),
    'Edited by:': _BookLabelMeta('Edited by', Icons.edit_note_rounded),
    'المحقق:': _BookLabelMeta('Editor', Icons.edit_note_rounded),
    'Publisher:': _BookLabelMeta('Publisher', Icons.business_rounded),
    'الناشر:': _BookLabelMeta('Publisher', Icons.business_rounded),
    'Edition:': _BookLabelMeta('Edition', Icons.format_list_numbered_rounded),
    'الطبعة:': _BookLabelMeta('Edition', Icons.format_list_numbered_rounded),
    'Number of Volumes:': _BookLabelMeta('Volumes', Icons.layers_rounded),
    'عدد الأجزاء:': _BookLabelMeta('Volumes', Icons.layers_rounded),
    'Number of Pages:': _BookLabelMeta('Pages', Icons.article_rounded),
    'عدد الصفحات:': _BookLabelMeta('Pages', Icons.article_rounded),
    'Year of Publication:': _BookLabelMeta('Year', Icons.calendar_today_rounded),
    'سنة النشر:': _BookLabelMeta('Year', Icons.calendar_today_rounded),
  };
}

// ── About Info Row ───────────────────────────────────────────────────────────

class _AboutInfoRow extends StatelessWidget {
  final _BookAboutField field;
  final bool isEn;
  final ColorScheme cs;

  const _AboutInfoRow({
    required this.field,
    required this.isEn,
    required this.cs,
  });

  @override
  Widget build(BuildContext ctx) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon badge
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              field.icon,
              size: 18,
              color: cs.primary,
            ),
          ),
          const Gap(12),
          // Label + value
          Expanded(
            child: Column(
              crossAxisAlignment: isEn
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.end,
              children: [
                Text(
                  field.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: cs.primary.withValues(alpha: 0.75),
                    fontFamily: isEn ? null : 'kufi',
                    letterSpacing: isEn ? 0.4 : 0,
                  ),
                  textDirection:
                      isEn ? TextDirection.ltr : TextDirection.rtl,
                ),
                const Gap(2),
                Text(
                  field.value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: ctx.theme.colorScheme.inversePrimary,
                    fontFamily: isEn ? null : 'naskh',
                    height: 1.5,
                  ),
                  textDirection:
                      isEn ? TextDirection.ltr : TextDirection.rtl,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Data classes ─────────────────────────────────────────────────────────────

class _BookAboutField {
  final String label;
  final String value;
  final IconData icon;
  const _BookAboutField({
    required this.label,
    required this.value,
    required this.icon,
  });
}

class _BookLabelMeta {
  final String label;
  final IconData icon;
  const _BookLabelMeta(this.label, this.icon);
}

// ═══════════════════════════════════════════════════════════════════════════
// BookNotDownloaded — download button with progress bar
// ═══════════════════════════════════════════════════════════════════════════

class BookNotDownloaded extends StatelessWidget {
  const BookNotDownloaded({
    super.key,
    required this.booksCtrl,
    required this.book,
    required this.bookInfo,
  });

  final BooksController booksCtrl;
  final Book book;
  final BookCollection bookInfo;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: double.infinity,
          child: CustomButton(
            onPressed: () async => await booksCtrl.downloadBook(
              book.bookNumber,
              book.bookType,
              bookInfo.bookUrlType,
            ),
            height: 44,
            width: Get.width,
            verticalPadding: 0.0,
            horizontalPadding: 0.0,
            isCustomSvgColor: true,
            svgPath: SvgPath.svgAudioDownload,
            backgroundColor: context.theme.colorScheme.surface,
            svgColor: context.theme.colorScheme.secondaryContainer,
            title: booksCtrl.state.downloading[book.bookNumber] == true
                ? 'downloading'.tr
                : 'download'.tr,
          ),
        ),
        Obx(
          () => booksCtrl.state.downloading[book.bookNumber] == true
              ? RoundedProgressBar(
                  height: 44,
                  style: RoundedProgressBarStyle(
                    borderWidth: 0,
                    widthShadow: 5,
                    backgroundProgress: context.theme.colorScheme.surface,
                    colorProgress: context.theme.colorScheme.primary,
                    colorProgressDark: context.theme.primaryColorLight
                        .withValues(alpha: 0.5),
                    colorBorder: context.theme.colorScheme.surface
                        .withValues(alpha: 0.1),
                    colorBackgroundIcon: Colors.transparent,
                  ),
                  margin: EdgeInsets.zero,
                  borderRadius: BorderRadius.circular(10),
                  percent:
                      booksCtrl.state.downloadProgress[book.bookNumber] ?? 0,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

part of '../books.dart';

class BookCoverWidget extends StatelessWidget {
  final Book? book;
  final int? bookNumber;
  final bool isInDetails;
  final bool? isSixthBooks;
  final bool? isNinthBooks;

  const BookCoverWidget({
    super.key,
    this.book,
    this.isInDetails = false,
    this.bookNumber,
    this.isSixthBooks = false,
    this.isNinthBooks = false,
  });

  bool get _isEn => Get.locale?.languageCode == 'en';

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.all(5.0),
        child: isInDetails
            ? _buildCard(context)
            : GestureDetector(
                onTap: () => Get.to(
                  () => ChaptersPage(
                    book: book!,
                    isSixthBooks: isSixthBooks!,
                    isNinthBooks: isNinthBooks!,
                  ),
                  transition: Transition.fade,
                ),
                child: _buildCard(context),
              ),
      ),
    );
  }

  Widget _buildCard(BuildContext context) {
    final double height = isInDetails
        ? context.customOrientation(210.h, 250.h)
        : context.customOrientation(140.h, 230.h);
    final double width = isInDetails
        ? context.customOrientation(155.w, 185.w)
        : context.customOrientation(100.w, 160.w);

    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.theme.colorScheme.primary,
            context.theme.colorScheme.primary.withValues(alpha: 0.80),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: context.theme.colorScheme.primary.withValues(alpha: 0.45),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: GetBuilder<LocalizationController>(
        builder: (_) => ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: _heroWidget(context),
        ),
      ),
    );
  }

  Widget _heroWidget(BuildContext context) {
    final isEn = _isEn;
    final title = isEn && book!.bookNameEn.isNotEmpty
        ? book!.bookNameEn
        : book!.bookName;
    final displayTitle = _getDisplayTitle(title, isEnglish: isEn);

    // Font size — bigger & bold as requested
    final double titleFontSize = isInDetails
        ? (isEn ? 15.0 : 17.0)
        : context.definePlatform(
            context.customOrientation(
              isEn ? 11.0.sp : 12.5.sp,
              isEn ? 9.0.sp : 10.0.sp,
            ),
            isEn ? 15.0 : 17.0,
          );

    return Stack(
      fit: StackFit.expand,
      children: [
        // ── Corner ornaments ─────────────────────────────────────────────
        Positioned(
          bottom: -6,
          right: -6,
          child: customSvgWithColor(
            SvgPath.svgDecorations,
            height: isInDetails ? 64 : context.customOrientation(36.h, 80.h),
            color: context.theme.canvasColor.withValues(alpha: 0.15),
          ),
        ),
        Positioned(
          top: -6,
          left: -6,
          child: RotatedBox(
            quarterTurns: 2,
            child: customSvgWithColor(
              SvgPath.svgDecorations,
              height: isInDetails ? 64 : context.customOrientation(36.h, 80.h),
              color: context.theme.canvasColor.withValues(alpha: 0.15),
            ),
          ),
        ),

        // ── Top accent bar ───────────────────────────────────────────────
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              color: context.theme.canvasColor.withValues(alpha: 0.30),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
          ),
        ),

        // ── Title — big, bold, 3 lines ───────────────────────────────────
        Padding(
          padding: EdgeInsets.fromLTRB(
            8,
            isInDetails ? 22.0 : 14.0,
            8,
            book!.pageTotal > 0 ? 22.0 : 10.0,
          ),
          child: Center(
            child: Text(
              displayTitle,
              style: TextStyle(
                fontSize: titleFontSize,
                fontWeight: FontWeight.bold,
                color: context.theme.canvasColor,
                height: 1.5,
                fontFamily: isEn ? null : 'kufi',
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    offset: const Offset(0, 1),
                    blurRadius: 3,
                  ),
                ],
              ),
              maxLines: 3,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              textDirection: isEn ? TextDirection.ltr : TextDirection.rtl,
            ),
          ),
        ),

        // ── Bottom page-count strip ──────────────────────────────────────
        if (book!.pageTotal > 0)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.18),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(12),
                ),
              ),
              child: Text(
                isEn
                    ? '${book!.pageTotal} pp.'
                    : '${book!.pageTotal.toString().convertNumbersToCurrentLang()} صفحة',
                style: TextStyle(
                  fontSize: isInDetails ? 10.0 : 8.0,
                  color: context.theme.canvasColor.withValues(alpha: 0.80),
                  fontFamily: isEn ? null : 'kufi',
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  String _getDisplayTitle(String title, {bool isEnglish = false}) {
    if (title.isEmpty) return '';
    if (!isEnglish) {
      // Strip edition suffix after '-' or '='
      final dashIdx = title.indexOf('-');
      final equalIdx = title.indexOf('=');
      int splitIdx = -1;
      if (dashIdx != -1 && equalIdx != -1) {
        splitIdx = dashIdx < equalIdx ? dashIdx : equalIdx;
      } else if (dashIdx != -1) {
        splitIdx = dashIdx;
      } else if (equalIdx != -1) {
        splitIdx = equalIdx;
      }
      final clean =
          splitIdx != -1 ? title.substring(0, splitIdx).trim() : title.trim();
      return _limitWords(clean, 3);
    } else {
      // Strip parenthetical edition notes
      final parenIdx = title.indexOf('(');
      final clean =
          parenIdx > 4 ? title.substring(0, parenIdx).trim() : title.trim();
      return _limitWords(clean, 4);
    }
  }

  String _limitWords(String text, int max) {
    if (text.isEmpty) return text;
    final words = text.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.length <= max) return words.join(' ');
    return words.take(max).join(' ');
  }
}

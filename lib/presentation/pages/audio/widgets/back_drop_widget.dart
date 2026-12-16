part of '../surah_audio.dart';

class BackDropWidget extends StatelessWidget {
  const BackDropWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return context.customOrientation(
      // ── Portrait layout ──────────────────────────────────────────────────
      Column(
        children: [
          const Gap(62), // height of custom app bar (56 + 2.5 accent line)
          _NowPlayingHeader(isLandscape: false),
          const Gap(4),
          _SectionDivider(),
          Flexible(
            child: _StyledSurahList(),
          ),
        ],
      ),
      // ── Landscape layout ─────────────────────────────────────────────────
      Row(
        children: [
          Expanded(flex: 4, child: _StyledSurahList()),
          Expanded(
            flex: 4,
            child: Stack(
              alignment: Alignment.center,
              children: [
                _NowPlayingHeader(isLandscape: true),
                _FullScreenButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Now playing header area (shows play banner + full-screen button)
// ─────────────────────────────────────────────────────────────────────────────
class _NowPlayingHeader extends StatelessWidget {
  final bool isLandscape;
  const _NowPlayingHeader({required this.isLandscape});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: isLandscape ? null : 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Decorative geometric background
          Positioned.fill(
            child: Opacity(
              opacity: 0.04,
              child: CustomPaint(painter: _GeometricPatternPainter()),
            ),
          ),
          // Now Playing banner
          Align(
            alignment: isLandscape
                ? AlignmentDirectional.centerStart
                : AlignmentDirectional.bottomStart,
            child: Obx(
              () => AudioCtrl.instance.state.isPlaying.value
                  ? const PlayBanner()
                  : const SizedBox.shrink(),
            ),
          ),
          // Full-screen button (portrait only)
          if (!isLandscape) const _FullScreenButton(),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Full-screen (expand) button — pill-shaped on the right edge
// ─────────────────────────────────────────────────────────────────────────────
class _FullScreenButton extends StatelessWidget {
  const _FullScreenButton();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Container(
        height: 48,
        width: 52,
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: context.theme.colorScheme.primaryContainer,
          borderRadius: const BorderRadiusDirectional.only(
            topStart: Radius.circular(16),
            bottomStart: Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: context.theme.primaryColor.withValues(alpha: .18),
              blurRadius: 10,
              offset: const Offset(-2, 0),
            ),
          ],
        ),
        child: CustomButton(
          onPressed: () => Get.to(
            () => const AudioSurahWithAyahs(),
            transition: Transition.fadeIn,
            binding: BindingsBuilder(() {
              Get.put(AudioSurahWithAyahsController());
            }),
          ),
          height: 40,
          width: 36,
          isCustomSvgColor: true,
          svgPath: SvgPath.svgAudioFullAudioScreen,
          svgColor: context.theme.colorScheme.primary,
          backgroundColor: Colors.transparent,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Styled surah list
// ─────────────────────────────────────────────────────────────────────────────
class _StyledSurahList extends StatelessWidget {
  const _StyledSurahList();

  @override
  Widget build(BuildContext context) {
    return QuranSurahList(
      marginBottom: 110.0,
      onTap: (index) async {
        await AudioCtrl.instance.selectSurahFromList(
          context,
          index,
          autoPlay: true,
        );
      },
      leadingChild: (context, index) => SurahDownloadButton(
        surahNumber: index + 1,
        style: SurahAudioStyle.defaults(
          isDark: themeCtrl.isDarkMode,
          context: context,
        ),
      ),
      isSelected: (i) => AudioCtrl.instance.isSelectedSurahIndex(i).value,
      controller: AudioCtrl.instance.state.surahListController,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Thin decorative gradient divider
// ─────────────────────────────────────────────────────────────────────────────
class _SectionDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      margin: const EdgeInsets.symmetric(horizontal: 48.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            context.theme.colorScheme.surface.withValues(alpha: .5),
            context.theme.colorScheme.surface,
            context.theme.colorScheme.surface.withValues(alpha: .5),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

// Simple 8-pointed star geometric pattern for decorative backgrounds
class _GeometricPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    const spacing = 44.0;
    for (double x = 0; x < size.width + spacing; x += spacing) {
      for (double y = 0; y < size.height + spacing; y += spacing) {
        final c = Offset(x, y);
        const r = 14.0;
        for (int i = 0; i < 8; i++) {
          final a1 = i * 3.14159 * 2 / 8;
          final a2 = a1 + 3.14159 / 8;
          canvas.drawLine(
            Offset(c.dx + r * _cos(a1), c.dy + r * _sin(a1)),
            Offset(c.dx + r * 0.4 * _cos(a2), c.dy + r * 0.4 * _sin(a2)),
            paint,
          );
        }
      }
    }
  }

  static double _cos(double a) {
    double x = a % (2 * 3.14159265);
    return 1 - x * x / 2 + x * x * x * x / 24;
  }

  static double _sin(double a) {
    double x = a % (2 * 3.14159265);
    return x - x * x * x / 6 + x * x * x * x * x / 120;
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

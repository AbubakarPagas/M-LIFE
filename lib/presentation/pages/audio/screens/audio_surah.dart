part of '../surah_audio.dart';

class AudioScreen extends StatelessWidget {
  AudioScreen({super.key});
  final quranCtrl = QuranController.instance;

  @override
  Widget build(BuildContext context) {
    final surahCtrl = AudioCtrl.instance;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, _) {
        if (didPop) return;
        surahCtrl.state.audioPlayer.stop();
        Navigator.pop(context);
      },
      child: Scaffold(
        backgroundColor: context.theme.colorScheme.primary,
        body: SafeArea(
          child: Container(
            color: context.theme.colorScheme.primaryContainer,
            child: Stack(
              children: [
                // ── Main content ──────────────────────────────────────────
                const BackDropWidget(),
                // ── Bottom player panel ───────────────────────────────────
                Align(
                  alignment: Alignment.bottomCenter,
                  child: _BottomPlayerPanel(),
                ),
                // ── Custom audio app bar ──────────────────────────────────
                _AudioAppBar(surahCtrl: surahCtrl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool get wantKeepAlive => true;
}

// ─────────────────────────────────────────────────────────────────────────────
// Custom Audio App Bar
// ─────────────────────────────────────────────────────────────────────────────
class _AudioAppBar extends StatefulWidget {
  final AudioCtrl surahCtrl;
  const _AudioAppBar({required this.surahCtrl});

  @override
  State<_AudioAppBar> createState() => _AudioAppBarState();
}

class _AudioAppBarState extends State<_AudioAppBar>
    with SingleTickerProviderStateMixin {
  bool _searchVisible = false;

  late final AnimationController _animCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  );

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    if (_searchVisible) {
      _animCtrl.reverse().then((_) {
        if (mounted) {
          setState(() => _searchVisible = false);
          widget.surahCtrl.surahState.textController.clear();
        }
      });
    } else {
      setState(() => _searchVisible = true);
      _animCtrl.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = context.theme.colorScheme.primary;
    final container = context.theme.colorScheme.primaryContainer;
    final surface = context.theme.colorScheme.surface;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Main bar row ───────────────────────────────────────────────────
        Container(
          height: 56,
          decoration: BoxDecoration(
            color: container,
            border: Border(
              bottom: BorderSide(
                color: primary.withValues(alpha: .10),
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: primary.withValues(alpha: .08),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ── Back ────────────────────────────────────────────────────
              _AppBarBtn(
                onTap: () {
                  widget.surahCtrl.state.audioPlayer.stop();
                  Get.back();
                },
                child: const SizedBox().customSvgWithColor(
                  SvgPath.svgHomeArrowBack,
                  height: 20,
                  color: primary,
                ),
              ),
              // ── Center: title or search ──────────────────────────────────
              Expanded(
                child: _searchVisible
                    ? _SearchField(
                        controller:
                            widget.surahCtrl.surahState.textController,
                        onChanged: (q) => AudioCtrl.instance.searchSurah(q),
                        onClear: _toggleSearch,
                        primary: primary,
                        container: container,
                        isRtl: isRtl,
                      )
                    : Center(
                        child: Text(
                          'quranAudio'.tr,
                          style: AppTextStyles.titleMedium().copyWith(
                            color: primary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
              ),
              // ── Search toggle ────────────────────────────────────────────
              _AppBarBtn(
                onTap: _toggleSearch,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: _searchVisible
                      ? Icon(
                          Icons.close_rounded,
                          key: const ValueKey('close'),
                          size: 20,
                          color: primary,
                        )
                      : SvgPicture.asset(
                          SvgPath.svgHomeSearch,
                          key: const ValueKey('search'),
                          height: 20,
                          colorFilter: ColorFilter.mode(primary, BlendMode.srcIn),
                        ),
                ),
              ),
              // ── Download manager button ───────────────────────────────
              _DownloadManagerBtn(primary: primary, surface: surface),
              const SizedBox(width: 4),
            ],
          ),
        ),
        // ── Thin gradient accent line ──────────────────────────────────────
        Container(
          height: 2.5,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                primary.withValues(alpha: 0),
                primary.withValues(alpha: .45),
                primary,
                primary.withValues(alpha: .45),
                primary.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Download Manager button with live downloaded-count badge
// ─────────────────────────────────────────────────────────────────────────────
class _DownloadManagerBtn extends StatelessWidget {
  final Color primary;
  final Color surface;
  const _DownloadManagerBtn({required this.primary, required this.surface});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(RoutesName.audioDownloads),
      child: SizedBox(
        width: 44,
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.download_for_offline_outlined,
                size: 20,
                color: primary,
              ),
            ),
            // Live count badge
            Positioned(
              top: 4,
              right: 4,
              child: StreamBuilder<List<AudioCacheEntry>>(
                stream: AudioCacheManager.instance.watchDownloaded(),
                builder: (context, snapshot) {
                  final count = snapshot.data?.length ?? 0;
                  if (count == 0) return const SizedBox.shrink();
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: primary.withValues(alpha: .2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      style: TextStyle(
                        color: primary,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'kufi',
                        height: 1.1,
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

// ─────────────────────────────────────────────────────────────────────────────
// Animated search text field
// ─────────────────────────────────────────────────────────────────────────────
class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final void Function(String) onChanged;
  final VoidCallback onClear;
  final Color primary;
  final Color container;
  final bool isRtl;

  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
    required this.primary,
    required this.container,
    required this.isRtl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: primary.withValues(alpha: .18),
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        autofocus: true,
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        onChanged: onChanged,
        style: TextStyle(
          color: primary,
          fontSize: 14,
          fontFamily: 'kufi',
        ),
        decoration: InputDecoration(
          hintText: 'searchToSurah'.tr,
          hintStyle: TextStyle(
            color: primary.withValues(alpha: .4),
            fontSize: 13,
            fontFamily: 'kufi',
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              Icons.close_rounded,
              size: 16,
              color: primary.withValues(alpha: .5),
            ),
            onPressed: onClear,
            padding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Generic tappable app bar button
// ─────────────────────────────────────────────────────────────────────────────
class _AppBarBtn extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;
  const _AppBarBtn({required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(child: child),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bottom player panel — drag handle + AnimatedCrossFade collapsed/expanded
// ─────────────────────────────────────────────────────────────────────────────
class _BottomPlayerPanel extends StatelessWidget {
  const _BottomPlayerPanel();

  @override
  Widget build(BuildContext context) {
    final surahCtrl = AudioCtrl.instance;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Drag handle pill ────────────────────────────────────────────
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragUpdate: (details) {
            if (details.primaryDelta != null) {
              if (details.primaryDelta! < -8) {
                surahCtrl.surahState.isPlayExpanded.value = true;
              } else if (details.primaryDelta! > 8) {
                surahCtrl.surahState.isPlayExpanded.value = false;
              }
            }
          },
          onTap: () {
            surahCtrl.surahState.isPlayExpanded.value =
                !surahCtrl.surahState.isPlayExpanded.value;
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 6),
            child: Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: context.theme.colorScheme.surface
                      .withValues(alpha: .45),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
        // ── Player card ─────────────────────────────────────────────────
        Container(
          width: context.customOrientation(Get.width, Get.width * .5),
          margin: const EdgeInsets.only(left: 12, right: 12, bottom: 8),
          decoration: BoxDecoration(
            color: context.theme.colorScheme.primaryContainer,
            borderRadius: const BorderRadius.all(Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: context.theme.primaryColor.withValues(alpha: .22),
                spreadRadius: 0,
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
            border: Border.all(
              color: context.theme.colorScheme.surface.withValues(alpha: .15),
              width: 1,
            ),
          ),
          child: Obx(
            () => AnimatedSize(
              duration: const Duration(milliseconds: 280),
              alignment: Alignment.bottomCenter,
              curve: Curves.easeOut,
              child: AnimatedCrossFade(
                duration: const Duration(milliseconds: 220),
                reverseDuration: const Duration(milliseconds: 220),
                secondCurve: Curves.easeOut,
                firstChild: SizedBox(
                  height: 73,
                  child: CollapsedPlayWidget(),
                ),
                secondChild: const PlayWidget(),
                crossFadeState: surahCtrl.surahState.isPlayExpanded.value
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

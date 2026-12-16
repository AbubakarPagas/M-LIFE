part of '../surah_audio.dart';

class PlayBanner extends StatelessWidget {
  const PlayBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: true,
      label: 'Play Banner',
      child: GestureDetector(
        onTap: () {
          AudioCtrl.instance.jumpToSurah(
            AudioCtrl.instance.state.selectedSurahIndex.value,
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
            decoration: BoxDecoration(
              color: context.theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: context.theme.colorScheme.surface.withValues(alpha: .25),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: context.theme.primaryColor.withValues(alpha: .18),
                  blurRadius: 12,
                  spreadRadius: 0,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Surah SVG name ──────────────────────────────────────
                Obx(
                  () => RepaintBoundary(
                    child: customSvgWithColor(
                      'assets/svg/surah_name/00${AudioCtrl.instance.state.currentAudioListSurahNum}.svg',
                      width: 100,
                      color: context.theme.colorScheme.inversePrimary,
                    ),
                  ),
                ),
                const Gap(10),
                // ── Vertical divider ────────────────────────────────────
                Container(
                  width: 2,
                  height: 24,
                  decoration: BoxDecoration(
                    color: context.theme.colorScheme.surface.withValues(
                      alpha: .4,
                    ),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
                const Gap(10),
                // ── Animated music visualizer ───────────────────────────
                MiniMusicVisualizer(
                  color: context.theme.colorScheme.surface,
                  width: 3,
                  height: 14,
                  animate: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

part of '../surah_audio.dart';

class CollapsedPlayWidget extends StatelessWidget {
  CollapsedPlayWidget({super.key});

  final surahCtrl = AudioCtrl.instance;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 73,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Playback controls ─────────────────────────────────────────
            Row(
              children: [
                SurahSkipToNext(),
                const Gap(2),
                // Play/pause in a subtle circle
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.theme.colorScheme.primary.withValues(
                      alpha: .08,
                    ),
                  ),
                  child: const OnlinePlayButton(),
                ),
                const Gap(2),
                SurahSkipToPrevious(),
              ],
            ),

            // ── Surah name + music visualizer ──────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Faint surah name watermark
                    Obx(
                      () => Opacity(
                        opacity: 0.08,
                        child: surahNameWidget(
                          AudioCtrl.instance.state.currentAudioListSurahNum
                              .toString(),
                          context.theme.colorScheme.primary,
                          height: 44,
                          width: 90,
                        ),
                      ),
                    ),
                    // Active surah name
                    Obx(
                      () => customSvgWithColor(
                        'assets/svg/surah_name/00${AudioCtrl.instance.state.currentAudioListSurahNum}.svg',
                        width: 90,
                        color: context.theme.colorScheme.inversePrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Reader picker ─────────────────────────────────────────────
            SurahChangeSurahReader(
              style: surahCtrl.surahAudioStyle,
              isDark: ThemeController.instance.isDarkMode,
            ),
          ],
        ),
      ),
    );
  }
}

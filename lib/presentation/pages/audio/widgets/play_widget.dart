part of '../surah_audio.dart';

class PlayWidget extends StatelessWidget {
  final Color? iconColor;
  final Color? backgroundColor;
  final bool? isFullScreen;
  const PlayWidget({
    super.key,
    this.iconColor,
    this.backgroundColor,
    this.isFullScreen = false,
  });

  @override
  Widget build(BuildContext context) {
    final surahCtrl = AudioCtrl.instance;
    final effectiveIconColor = iconColor ?? context.theme.colorScheme.primary;
    final effectiveBgColor =
        backgroundColor ?? context.theme.colorScheme.primaryContainer;

    return SizedBox(
      height: isFullScreen == true ? 180 : 220,
      width: context.customOrientation(Get.width, Get.width * .5),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Watermark surah name
          Obx(
            () => Opacity(
              opacity: .06,
              child: surahNameWidget(
                surahCtrl.state.currentAudioListSurahNum.value.toString(),
                effectiveIconColor,
                height: 100,
                width: 160,
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // ── Top bar: collapse handle + reader picker ────────────────
              if (isFullScreen == false) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Collapse handle (left)
                      _CollapseHandle(
                        onTap: () =>
                            surahCtrl.surahState.isPlayExpanded.value = false,
                        iconColor: effectiveIconColor,
                      ),
                      // Reader picker (right)
                      Flexible(
                        child: SurahChangeSurahReader(
                          style: surahCtrl.surahAudioStyle,
                          isDark: ThemeController.instance.isDarkMode,
                        ),
                      ),
                    ],
                  ),
                ),
                const Gap(4),
              ],

              // ── Seek bar ────────────────────────────────────────────────
              SurahSeekBar(
                customColor: effectiveBgColor,
                activeTrackColor: effectiveIconColor,
                thumbColor: effectiveIconColor,
              ),

              // ── Controls row ────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // ── Backward 5 s ──────────────────────────────────
                        _AudioIconBtn(
                          label: 'backward'.tr,
                          svgPath: SvgPath.svgBackward,
                          color: effectiveIconColor,
                          size: 26,
                          onTap: () => surahCtrl.state.audioPlayer.seek(
                            Duration(
                              seconds:
                                  surahCtrl.state.seekNextSeconds.value -= 5,
                            ),
                          ),
                        ),
                        // ── Skip to next surah ────────────────────────────
                        SurahSkipToNext(iconColor: effectiveIconColor),
                        // ── Play / Pause ──────────────────────────────────
                        _PlayPauseRing(
                          iconColor: effectiveIconColor,
                          bgColor: effectiveBgColor,
                        ),
                        // ── Skip to previous surah ────────────────────────
                        SurahSkipToPrevious(iconColor: effectiveIconColor),
                        // ── Forward 5 s ───────────────────────────────────
                        _AudioIconBtn(
                          label: 'rewind'.tr,
                          svgPath: SvgPath.svgRewind,
                          color: effectiveIconColor,
                          size: 26,
                          onTap: () => surahCtrl.state.audioPlayer.seek(
                            Duration(
                              seconds:
                                  surahCtrl.state.seekNextSeconds.value += 5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // ── Repeat button (trailing end) ─────────────────────
                    RepeatWidget(iconColor: backgroundColor),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Collapse arrow handle (mini pill with down-arrow)
// ─────────────────────────────────────────────────────────────────────────────
class _CollapseHandle extends StatelessWidget {
  final VoidCallback onTap;
  final Color iconColor;
  const _CollapseHandle({required this.onTap, required this.iconColor});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 32,
        width: 32,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: .10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: customSvgWithColor(
            SvgPath.svgHomeArrowDown,
            color: iconColor,
            height: 14,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Play/Pause wrapped in a subtle ring for visual weight
// ─────────────────────────────────────────────────────────────────────────────
class _PlayPauseRing extends StatelessWidget {
  final Color iconColor;
  final Color bgColor;
  const _PlayPauseRing({required this.iconColor, required this.bgColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: iconColor.withValues(alpha: .22),
            blurRadius: 14,
            spreadRadius: 1,
          ),
        ],
      ),
      child: OnlinePlayButton(iconColor: iconColor),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Generic icon button for backward / forward taps
// ─────────────────────────────────────────────────────────────────────────────
class _AudioIconBtn extends StatelessWidget {
  final String label;
  final String svgPath;
  final Color color;
  final double size;
  final VoidCallback onTap;
  const _AudioIconBtn({
    required this.label,
    required this.svgPath,
    required this.color,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: customSvgWithColor(svgPath, height: size, color: color),
        ),
      ),
    );
  }
}

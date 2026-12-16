part of '../surah_audio.dart';

class LastListen extends StatelessWidget {
  LastListen({super.key});

  final surahAudioCtrl = AudioCtrl.instance;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      width: Get.width,
      margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: context.theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.theme.colorScheme.surface.withValues(alpha: .18),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: context.theme.primaryColor.withValues(alpha: .08),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Label (rotated, vertical) ─────────────────────────────────
          RotatedBox(
            quarterTurns: 3,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Text(
                'lastListen'.tr,
                style: AppTextStyles.titleSmall().copyWith(
                  fontSize: 11,
                  color: context.theme.colorScheme.surface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const Gap(8.0),
          // ── Accent bar ────────────────────────────────────────────────
          Container(
            width: 3,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  context.theme.colorScheme.surface.withValues(alpha: .3),
                  context.theme.colorScheme.surface,
                  context.theme.colorScheme.surface.withValues(alpha: .3),
                ],
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Gap(10),
          // ── Tappable content ──────────────────────────────────────────
          Expanded(
            child: Semantics(
              button: true,
              enabled: true,
              label: 'lastListen'.tr,
              child: GestureDetector(
                onTap: () {
                  surahAudioCtrl.lastListenSurahOnTap(context: context);
                  surahAudioCtrl.state.isSheetOpen.value = true;
                  surahAudioCtrl.jumpToSurah(
                    surahAudioCtrl.state.selectedSurahIndex.value,
                  );
                },
                child: Row(
                  children: [
                    // Surah name badge
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 36,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: context.theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: context.theme.colorScheme.surface
                                    .withValues(alpha: .2),
                                width: 1,
                              ),
                            ),
                            child: Obx(
                              () => customSvgWithColor(
                                'assets/svg/surah_name/00${surahAudioCtrl.state.selectedSurahIndex.value + 1}.svg',
                                width: 90,
                                color:
                                    context.theme.colorScheme.inversePrimary,
                              ),
                            ),
                          ),
                          const Gap(4),
                          if (context.mounted)
                            GetX<AudioCtrl>(
                              builder: (c) => Text(
                                surahAudioCtrl.formatDuration(
                                  Duration(
                                    seconds: c.state.lastPosition.value,
                                  ),
                                ).convertNumbersToCurrentLang(),
                                style: AppTextStyles.titleSmall().copyWith(
                                  fontSize: 12,
                                  color: context.theme.colorScheme.surface
                                      .withValues(alpha: .8),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Arrow
                    RotatedBox(
                      quarterTurns: alignmentLayout(1, 3),
                      child: customSvgWithColor(
                        SvgPath.svgHomeArrowDown,
                        color: context.theme.colorScheme.surface,
                        height: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

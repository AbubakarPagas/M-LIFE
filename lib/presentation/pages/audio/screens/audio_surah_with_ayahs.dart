part of '../surah_audio.dart';

class AudioSurahWithAyahs extends GetView<AudioSurahWithAyahsController> {
  const AudioSurahWithAyahs({super.key});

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
        backgroundColor: context.theme.primaryColor,
        body: SafeArea(
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              // ── Subtle geometric background ─────────────────────────────
              Positioned.fill(
                child: Opacity(
                  opacity: 0.03,
                  child: CustomPaint(painter: _GeometricPatternPainter()),
                ),
              ),

              context.customOrientation(
                // ── Portrait ───────────────────────────────────────────
                Column(
                  children: [
                    _CloseButton(isPortrait: true),
                    const Spacer(),
                    _ReaderSurahRow(surahCtrl: surahCtrl),
                    const Gap(12),
                    Obx(() {
                      final isAvailable =
                          controller.segState.isSegmentsAvailable.value;
                      final surahNum =
                          controller
                              .segState
                              .currentSegmentSurahNumber
                              .value ??
                          surahCtrl.state.currentAudioListSurahNum.value;
                      return isAvailable
                          ? _buildAyahTracker(context, surahCtrl, surahNum)
                          : _buildSurahInfoCard(context, surahCtrl, surahNum);
                    }),
                    const Gap(12),
                    const Spacer(),
                    PlayWidget(
                      iconColor: context.theme.canvasColor,
                      backgroundColor: context.theme.primaryColorLight,
                      isFullScreen: true,
                    ),
                    const Gap(8),
                  ],
                ),

                // ── Landscape ──────────────────────────────────────────
                Stack(
                  alignment: AlignmentDirectional.topStart,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: PlayWidget(
                            iconColor: context.theme.canvasColor,
                            backgroundColor: context.theme.primaryColorLight,
                            isFullScreen: true,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              const Spacer(),
                              Obx(() {
                                final isAvailable = controller
                                    .segState
                                    .isSegmentsAvailable
                                    .value;
                                final surahNum =
                                    controller
                                        .segState
                                        .currentSegmentSurahNumber
                                        .value ??
                                    surahCtrl
                                        .state
                                        .currentAudioListSurahNum
                                        .value;
                                return isAvailable
                                    ? _buildAyahTracker(
                                        context,
                                        surahCtrl,
                                        surahNum,
                                      )
                                    : _buildSurahInfoCard(
                                        context,
                                        surahCtrl,
                                        surahNum,
                                      );
                              }),
                              const Gap(8),
                              _ReaderSurahRow(surahCtrl: surahCtrl),
                              const Gap(8),
                            ],
                          ),
                        ),
                      ],
                    ),
                    _CloseButton(isPortrait: false),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Ayah word tracker card (when segments are available) ─────────────────
  Widget _buildAyahTracker(
    BuildContext context,
    AudioCtrl surahCtrl,
    int surahNum,
  ) {
    final ayahNum = controller.segState.currentSegmentAyahNumber.value ?? 1;
    final wordNum = controller.segState.currentSegmentWordIndex.value ?? 1;
    final selectedWordRef = WordRef(
      surahNumber: surahNum,
      ayahNumber: ayahNum,
      wordNumber: wordNum,
    );
    return AnimatedSize(
      duration: const Duration(milliseconds: 400),
      reverseDuration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Container(
          height: context.customOrientation(250.0, 300.0),
          width: Get.width,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            color: context.theme.colorScheme.primaryContainer,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            border: Border.all(
              color: context.theme.colorScheme.surface.withValues(alpha: .2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: context.theme.primaryColor.withValues(alpha: .10),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: IgnorePointer(
                    child: GetSingleAyah(
                      surahNumber: surahNum,
                      ayahNumber: ayahNum,
                      textHeight: 2,
                      enableWordSelection: true,
                      isDark: ThemeController.instance.isDarkMode,
                      externalSelectedWordRef: selectedWordRef,
                      textAlign: TextAlign.center,
                      textColor: context.theme.canvasColor,
                      selectedWordColor: context.theme.colorScheme.surface
                          .withValues(alpha: .5),
                      onWordTap: (_) {},
                      enabledTajweed:
                          QuranCtrl.instance.state.isTajweedEnabled.value,
                    ),
                  ),
                ),
              ),
              if (SegmentConstants.isMp3Quran(
                surahCtrl.state.surahReaderIndex.value,
              ))
                Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Text(
                    'autoTimingsNotice'.tr,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.titleSmall().copyWith(
                      fontSize: 11,
                      color: context.theme.colorScheme.primary.withValues(
                        alpha: .6,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Surah info card (when segments are not available) ────────────────────
  Widget _buildSurahInfoCard(
    BuildContext context,
    AudioCtrl surahCtrl,
    int surahNum,
  ) {
    final surah = QuranCtrl.instance.surahs.firstWhere(
      (s) => s.surahNumber == surahNum,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        width: Get.width,
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
        decoration: BoxDecoration(
          color: context.theme.canvasColor,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          border: Border.all(
            color: context.theme.colorScheme.surface.withValues(alpha: .2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: context.theme.primaryColor.withValues(alpha: .08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: 0.06,
              child: customLottieWithColor(
                LottieConstants.assetsLottieQuranAuIc,
                height: 220,
                width: 220,
                isRepeat: false,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                surahNameWidget(
                  surahNum.toString(),
                  context.theme.primaryColorDark,
                  height: 70,
                ),
                const Gap(14.0),
                Container(
                  height: 2,
                  width: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(1),
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        context.theme.primaryColorDark.withValues(alpha: .4),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                const Gap(14.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _infoChip(
                      context,
                      surah.revelationType?.tr ?? '',
                      Icons.place_outlined,
                    ),
                    const Gap(14.0),
                    _infoChip(
                      context,
                      '${'aya_count'.tr} ${surah.ayahs.length}'
                          .convertNumbersToCurrentLang(),
                      Icons.format_list_numbered_rounded,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(BuildContext context, String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: context.theme.primaryColorDark.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: context.theme.primaryColorDark.withValues(alpha: .15),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: context.theme.primaryColorDark),
          const Gap(5.0),
          Text(
            text,
            style: AppTextStyles.titleSmall().copyWith(
              color: context.theme.primaryColorLight,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reader name + surah name pill row
// ─────────────────────────────────────────────────────────────────────────────
class _ReaderSurahRow extends StatelessWidget {
  final AudioCtrl surahCtrl;
  const _ReaderSurahRow({required this.surahCtrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: context.theme.primaryColorLight.withValues(alpha: .18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.theme.colorScheme.surface.withValues(alpha: .22),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GetBuilder<AudioCtrl>(
            id: 'change_surah_reader',
            builder: (c) => Text(
              ReadersConstants
                  .activeSurahReaders[c.state.surahReaderIndex.value]
                  .name
                  .tr,
              style: AppTextStyles.titleMedium().copyWith(
                color: context.theme.colorScheme.surface,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            height: 24,
            width: 1,
            margin: const EdgeInsets.symmetric(horizontal: 12.0),
            decoration: BoxDecoration(
              color: context.theme.colorScheme.surface.withValues(alpha: .5),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          Obx(
            () => surahNameWidget(
              surahCtrl.state.currentAudioListSurahNum.value.toString(),
              context.theme.colorScheme.surface,
              height: 44,
              width: 70,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Close / collapse button for the full-screen player
// ─────────────────────────────────────────────────────────────────────────────
class _CloseButton extends StatelessWidget {
  final bool isPortrait;
  const _CloseButton({required this.isPortrait});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isPortrait
          ? Alignment.topCenter
          : AlignmentDirectional.topStart,
      child: Container(
        height: isPortrait ? 48 : 44,
        width: isPortrait ? 48 : 90,
        margin: const EdgeInsets.only(top: 4),
        alignment: Alignment.bottomCenter,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: context.theme.primaryColorLight.withValues(alpha: .18),
          borderRadius: isPortrait
              ? const BorderRadius.all(Radius.circular(14))
              : const BorderRadiusDirectional.only(
                  bottomEnd: Radius.circular(14),
                  bottomStart: Radius.circular(14),
                ),
          border: Border.all(
            color: context.theme.colorScheme.surface.withValues(alpha: .18),
            width: 1,
          ),
        ),
        child: CustomButton(
          onPressed: () => Get.back(),
          height: 36,
          width: 36,
          isCustomSvgColor: true,
          svgPath: SvgPath.svgHomeClose,
          svgColor: context.theme.colorScheme.primary,
          backgroundColor: context.theme.canvasColor,
        ),
      ),
    );
  }
}

part of '../surah_audio.dart';

class SurahAudioList extends StatelessWidget {
  SurahAudioList({super.key});

  final QuranController quranCtrl = QuranController.instance;
  final surahAudioCtrl = AudioCtrl.instance;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(
        bottom: 110.0,
        right: 12.0,
        left: 12.0,
        top: 8.0,
      ),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(
          width: 1,
          color: Theme.of(context).colorScheme.primary.withValues(alpha: .15),
        ),
        color: context.theme.colorScheme.primaryContainer,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          addAutomaticKeepAlives: true,
          itemCount: quranCtrl.state.surahs.length,
          controller: surahAudioCtrl.state.surahListController,
          scrollDirection: Axis.vertical,
          padding: EdgeInsets.zero,
          itemBuilder: (_, index) {
            final surah = quranCtrl.state.surahs[index];

            return Obx(
              () {
                final isSelected =
                    surahAudioCtrl.isSelectedSurahIndex(index).value;
                return Column(
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(0),
                        splashColor: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: .08),
                        onTap: () async {
                          await surahAudioCtrl.selectSurahFromList(
                            context,
                            index,
                            autoPlay: true,
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 68,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withValues(alpha: .10)
                                : Colors.transparent,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                // ── Number badge ──────────────────────────
                                SizedBox(
                                  width: 44,
                                  height: 44,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      RepaintBoundary(
                                        child: customSvgWithCustomColor(
                                          'assets/svg/sora_num.svg',
                                        ),
                                      ),
                                      Text(
                                        surah.surahNumber
                                            .toString()
                                            .convertNumbersToCurrentLang(),
                                        style: TextStyle(
                                          color: Theme.of(context).hintColor,
                                          fontFamily: 'kufi',
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          height: 1.8,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Gap(8),

                                // ── Surah name + transliteration ──────────
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      RepaintBoundary(
                                        child: customSvgWithColor(
                                          'assets/svg/surah_name/00${index + 1}.svg',
                                          width: 90,
                                          color: isSelected
                                              ? context.theme.colorScheme.surface
                                              : context
                                                    .theme
                                                    .colorScheme
                                                    .inversePrimary,
                                        ),
                                      ),
                                      const Gap(2),
                                      Text(
                                        surah.englishName,
                                        style: TextStyle(
                                          fontFamily: 'naskh',
                                          fontWeight: FontWeight.w500,
                                          fontSize: 11,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .surface
                                              .withValues(alpha: .7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // ── Playing visualizer ────────────────────
                                if (isSelected &&
                                    surahAudioCtrl.state.isPlaying.value)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 6.0),
                                    child: MiniMusicVisualizer(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.surface,
                                      width: 3,
                                      height: 13,
                                      animate: true,
                                    ),
                                  ),

                                // ── Download button ───────────────────────
                                SurahDownloadButton(
                                  surahNumber: index + 1,
                                  style: SurahAudioStyle.defaults(
                                    isDark: themeCtrl.isDarkMode,
                                    context: context,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Thin divider
                    if (index < quranCtrl.state.surahs.length - 1)
                      Divider(
                        height: 1,
                        thickness: 0.5,
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: .10),
                        indent: 56,
                        endIndent: 16,
                      ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

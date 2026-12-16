part of '../surah_audio.dart';

class RepeatWidget extends StatelessWidget {
  final Color? iconColor;
  RepeatWidget({super.key, this.iconColor});

  final surahAudioCtrl = AudioCtrl.instance;

  @override
  Widget build(BuildContext context) {
    // Pick a text-direction-aware trailing alignment
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: StreamBuilder<LoopMode>(
          stream: surahAudioCtrl.state.audioPlayer.loopModeStream,
          builder: (context, snapshot) {
            final loopMode = snapshot.data ?? LoopMode.off;
            const cycleModes = [LoopMode.off, LoopMode.all];
            final isActive = loopMode == LoopMode.all;

            // Active / inactive accent
            final activeColor = iconColor != null
                ? context.theme.colorScheme.primary
                : context.theme.canvasColor;
            final inactiveColor = (iconColor ?? context.theme.primaryColorLight)
                .withValues(alpha: .35);

            return Semantics(
              button: true,
              label: isActive ? 'repeat on' : 'repeat off',
              child: GestureDetector(
                onTap: () {
                  surahAudioCtrl.state.audioPlayer.setLoopMode(
                    cycleModes[
                        (cycleModes.indexOf(loopMode) + 1) % cycleModes.length],
                  );
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color: isActive
                        ? (iconColor ?? context.theme.primaryColorLight)
                            .withValues(alpha: .9)
                        : (iconColor ?? context.theme.primaryColorLight)
                            .withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: (iconColor ??
                                      context.theme.primaryColorLight)
                                  .withValues(alpha: .3),
                              blurRadius: 8,
                              spreadRadius: 0,
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: customSvgWithColor(
                      SvgPath.svgAudioLoop,
                      height: 20,
                      color: isActive ? activeColor : inactiveColor,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

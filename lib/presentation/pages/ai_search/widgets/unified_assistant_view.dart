part of '../ai_search.dart';

/// Unified assistant conversation view — Quran + Islamic sciences in one chat.
///
/// Replaces the former AssistantView / HeekmahAssistantView. Reads from
/// [state.assistantMessages] and delegates sends to [ctrl.sendMessage()].
///
/// [textColor] and [iconColor] let the caller supply appropriate colors for
/// the page background — the AI search page now passes [primaryColor] so
/// messages are dark and readable on the light body background.
class UnifiedAssistantView extends StatelessWidget {
  final Color? textColor;
  final Color? iconColor;
  final bool isInMidad;

  UnifiedAssistantView({
    super.key,
    this.textColor,
    this.iconColor,
    this.isInMidad = true,
  });

  final ctrl = AiSearchController.instance;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Empty state: welcome screen + suggestion chips.
      if (ctrl.state.isAssistantEmpty &&
          ctrl.state.assistantError.value.isEmpty) {
        return _buildEmptyState(context);
      }
      // Active conversation: message list.
      return _buildConversation(context);
    });
  }

  /// Welcome screen shown before the first message is sent.
  Widget _buildEmptyState(BuildContext context) {
    final theme = context.theme;
    // Resolve the display tint: caller-supplied → primary (dark on light bg).
    final tint = textColor ?? theme.primaryColor;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconWidget(isOnlineMode: true, iconColor: iconColor),
            const Gap(8),
            Text(
              'unifiedWelcomeDesc'.tr,
              style: AppTextStyles.titleMedium(
                fontSize: 14,
                color: tint.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const Gap(32),
            // Suggestion chips — soft primary tint on the light background.
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: _defaultSuggestions
                  .map((s) => _suggestionChip(context, s, tint))
                  .toList(),
            ),
            const Gap(32),
            MidadNoteWidget(
              horizontalMargin: 0.0,
              iconColor: iconColor,
              textColor: textColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _suggestionChip(BuildContext context, String text, Color tint) {
    return ContainerButton(
      title: text,
      horizontalPadding: 8.0,
      backgroundColor: tint.withValues(alpha: 0.08),
      titleStyle: AppTextStyles.titleSmall(color: tint),
      onPressed: () {
        ctrl.state.searchTextEditing.text = text;
        ctrl.sendMessage(text);
        FocusManager.instance.primaryFocus?.unfocus();
      },
    );
  }

  /// Active conversation: ListView of [MessageBubble] items + thinking indicator.
  Widget _buildConversation(BuildContext context) {
    final theme = context.theme;
    return SelectionArea(
      child: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Scrollbar(
                  controller: ctrl.assistantScrollController,
                  thumbVisibility: true,
                  thickness: 10,
                  child: ListView.builder(
                    controller: ctrl.assistantScrollController,
                    padding: const EdgeInsets.only(top: 16, bottom: 16),
                    // +1 for the top icon, +1 for the thinking indicator (if shown).
                    itemCount:
                        ctrl.state.assistantMessages.length +
                        (isInMidad == true ? 1 : 0) +
                        (ctrl.state.isAssistantThinking.value ? 1 : 0),
                    itemBuilder: (context, index) {
                      final iconOffset = isInMidad == true ? 1 : 0;
                      // First item: Midad icon.
                      if (isInMidad == true && index == 0) {
                        return IconWidget(
                          isOnlineMode: true,
                          iconColor: iconColor,
                        );
                      }
                      // Last item (when thinking): inline indicator.
                      final msgCount = ctrl.state.assistantMessages.length;
                      if (ctrl.state.isAssistantThinking.value &&
                          index == iconOffset + msgCount) {
                        return IgnorePointer(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                            ),
                            child: Obx(() {
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    'thinking'.tr,
                                    style: AppTextStyles.titleMedium(
                                      fontSize: 18,
                                      color: textColor ?? theme.primaryColor,
                                    ),
                                  ),
                                  const Gap(8),
                                ],
                              );
                            }),
                          ),
                        );
                      }
                      // Regular message items.
                      final msgIndex = index - iconOffset;
                      final message = ctrl.state.assistantMessages[msgIndex];
                      if (message.isTool) return const SizedBox.shrink();
                      // Locate the user question that preceded this assistant reply.
                      String? question;
                      if (message.isAssistant) {
                        for (int i = msgIndex - 1; i >= 0; i--) {
                          final prev = ctrl.state.assistantMessages[i];
                          if (prev.isUser) {
                            question = prev.content;
                            break;
                          }
                        }
                      }
                      // Determine if this is the last assistant message (for streaming).
                      bool isLast = false;
                      if (message.isAssistant) {
                        for (
                          int i = ctrl.state.assistantMessages.length - 1;
                          i >= 0;
                          i--
                        ) {
                          if (ctrl.state.assistantMessages[i].isAssistant) {
                            isLast = (i == msgIndex);
                            break;
                          }
                        }
                      }
                      return MessageBubble(
                        message: message,
                        associatedQuestion: question,
                        isLastMessage: isLast,
                        textColor: textColor,
                        iconColor: iconColor,
                      );
                    },
                  ),
                ),
              ),
              // Error banner.
              Obx(() {
                final err = ctrl.state.assistantError.value;
                if (err.isEmpty) return const SizedBox.shrink();
                return Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: theme.colorScheme.error.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      err,
                      style: AppTextStyles.titleMedium(
                        fontSize: 13,
                        color: textColor ?? theme.colorScheme.error,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  /// Fixed Arabic suggestions — Midad is an Arabic-only assistant.
  static const List<String> _defaultSuggestions = [
    'ما تفسير آية الكرسي في تفسير السعدي؟',
    'أحاديث عن الصبر',
    'ما حكم الصلاة في الثوب النجس؟',
    'ما سبب نزول آية المباهلة؟',
    'من هو مالك بن أنس؟',
  ];
}

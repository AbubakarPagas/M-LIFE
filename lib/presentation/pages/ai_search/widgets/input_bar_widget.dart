part of '../ai_search.dart';

/// Shared input bar for the Midad AI search screen — mode-aware.
///
/// Semantic mode: routes input to [ctrl.search()] and shows [SectionFilterWidget].
/// Assistant mode: routes input to [ctrl.sendMessage()] and shows
/// [ToolCallIndicator] during tool execution or [ModelSelectorWidget] when idle.
class InputBarWidget extends StatelessWidget {
  InputBarWidget({super.key});
  final ctrl = AiSearchController.instance;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final primary = theme.primaryColor;
    // Soft primary tint for the input container on the light body background.
    final inputBg = primary.withValues(alpha: 0.06);
    final inputBorder = primary.withValues(alpha: 0.14);

    return Material(
      color: Colors.transparent,
      elevation: 0,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        decoration: BoxDecoration(
          color: inputBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: inputBorder),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              // Top row: text field + clear button.
              Obx(() {
                final isAssistant =
                    ctrl.state.midasMode.value == MidasMode.assistant;
                final hasText = ctrl.state.hasInputText.value;
                return Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: TextField(
                          minLines: 1,
                          maxLines: 5,
                          keyboardType: TextInputType.multiline,
                          controller: ctrl.state.searchTextEditing,
                          cursorColor: primary,
                          style: AppTextStyles.titleMedium(
                            color: primary,
                            fontSize: 15,
                          ),
                          decoration: InputDecoration(
                            hintText: 'askMidad'.tr,
                            hintStyle: AppTextStyles.titleMedium(
                              color: primary.withValues(alpha: 0.4),
                              fontSize: 15,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                          ),
                          textInputAction: TextInputAction.send,
                          onSubmitted: (query) {
                            if (query.trim().isEmpty) return;
                            if (isAssistant) {
                              if (!ctrl.state.isAssistantThinking.value) {
                                ctrl.sendMessage(query);
                                FocusManager.instance.primaryFocus?.unfocus();
                              }
                            } else {
                              ctrl.search(query);
                              FocusManager.instance.primaryFocus?.unfocus();
                            }
                          },
                        ),
                      ),
                    ),
                    // Clear button.
                    if (hasText)
                      IconButton(
                        onPressed: () {
                          ctrl.state.searchTextEditing.clear();
                          if (!isAssistant) ctrl.clearSearch();
                        },
                        icon: Icon(
                          Icons.close,
                          size: 18,
                          color: primary.withValues(alpha: 0.4),
                        ),
                      )
                    else
                      const SizedBox(width: 12),
                  ],
                );
              }),
              // Bottom row: send button + side widget.
              Obx(() {
                final isAssistant =
                    ctrl.state.midasMode.value == MidasMode.assistant;
                final hasText = ctrl.state.hasInputText.value;
                final isBusy = isAssistant &&
                    (ctrl.state.isAssistantThinking.value ||
                        ctrl.state.currentToolName.value.isNotEmpty);
                return Row(
                  children: [
                    // Send button or busy spinner.
                    if (isBusy)
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: primary,
                          ),
                        ),
                      )
                    else
                      IconButton(
                        onPressed: hasText
                            ? () {
                                final query =
                                    ctrl.state.searchTextEditing.text.trim();
                                if (query.isEmpty) return;
                                if (isAssistant) {
                                  ctrl.sendMessage(query);
                                } else {
                                  ctrl.state.currentQuery.value = query;
                                  ctrl.search(query);
                                }
                                FocusManager.instance.primaryFocus?.unfocus();
                              }
                            : null,
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            // Active: solid primary fill; inactive: ghost tint.
                            color: hasText
                                ? primary
                                : primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.arrow_upward,
                            size: 18,
                            color: hasText
                                ? context.theme.colorScheme.secondary
                                : primary.withValues(alpha: 0.35),
                          ),
                        ),
                      ),
                    // Side widget: tool indicator / model selector / section filter.
                    if (isAssistant)
                      Expanded(
                        child: ctrl.state.currentToolName.value.isNotEmpty
                            ? ToolCallIndicator(
                                toolName: ctrl.state.currentToolName.value,
                              )
                            : ModelSelectorWidget(),
                      )
                    else
                      SectionFilterWidget(),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

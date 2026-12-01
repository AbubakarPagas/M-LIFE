part of '../ai_search.dart';

/// A single message bubble in the AI assistant conversation — ChatGPT-style.
///
/// - **User message**: right-aligned bubble, filled with the brand primary color.
///   Text uses the gold [surface] accent so it reads on the dark bubble.
/// - **Assistant message**: full-width, no bubble container. Main text is rendered
///   via [StreamingTextMarkdown] with Markdown support, followed by quotation
///   cards and copy/share action buttons.
class MessageBubble extends StatelessWidget {
  MessageBubble({
    super.key,
    required this.message,
    this.associatedQuestion,
    this.isLastMessage = false,
    this.textColor,
    this.iconColor,
  });

  final ChatMessage message;

  /// The user question that preceded this assistant reply (used when copying/sharing).
  final String? associatedQuestion;

  /// Whether this is the most recent assistant message (triggers word-by-word streaming).
  final bool isLastMessage;

  /// Text color override — parent passes [primaryColor] on the light background.
  final Color? textColor;

  /// Icon / accent color override.
  final Color? iconColor;

  final ctrl = AiSearchController.instance;

  @override
  Widget build(BuildContext context) {
    if (message.isAssistant) return _buildAssistantAnswer(context);
    return _buildUserQuestion(context);
  }

  // ── User message bubble ───────────────────────────────────────────────────
  Widget _buildUserQuestion(BuildContext context) {
    final theme = context.theme;
    final bubbleBg = theme.primaryColor;
    // Gold surface accent reads well on the dark primary bubble.
    final bubbleText = iconColor ?? theme.colorScheme.surface;
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(maxWidth: Get.width * 0.82),
        margin: const EdgeInsets.only(right: 16, left: 48, top: 8, bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: bubbleBg,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(4),
            bottomLeft: Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: bubbleBg.withValues(alpha: 0.18),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Text(
            message.content,
            style: AppTextStyles.titleMedium(
              fontSize: 17,
              height: 1.4,
              color: bubbleText,
            ),
          ),
        ),
      ),
    );
  }

  // ── Assistant answer ──────────────────────────────────────────────────────
  /// Full-width answer: Markdown text + quotation cards + copy/share buttons.
  /// Only the latest live message streams word-by-word; all others render instantly.
  Widget _buildAssistantAnswer(BuildContext context) {
    final theme = context.theme;
    final ctrl = AiSearchController.instance;
    // On the light background [textColor] is [primaryColor] (dark, legible).
    // Falls back to [canvasColor] when this widget is reused on a dark surface.
    final answerText = textColor ?? theme.primaryColor;
    final shouldStream = ctrl.state.shouldStreamAssistant(
      message.content,
      isLastMessage: isLastMessage,
    );
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Main answer text with Markdown rendering + optional word-by-word stream.
          if (message.content.trim().isNotEmpty)
            Directionality(
              textDirection: TextDirection.rtl,
              child: DefaultTextStyle(
                style: AppTextStyles.titleMedium(
                  fontSize: 17,
                  height: 1.6,
                  color: answerText,
                ),
                child: StreamingTextMarkdown(
                  text: message.content,
                  wordByWord: true,
                  chunkSize: 1,
                  markdownEnabled: true,
                  animationsEnabled: shouldStream,
                  styleSheet: AppTextStyles.titleMedium(
                    fontSize: 17,
                    height: 1.6,
                    color: answerText,
                  ),
                  textDirection: TextDirection.rtl,
                  fadeInEnabled: false,
                  onComplete: shouldStream
                      ? () => ctrl.state.markAssistantStreamed()
                      : null,
                  highlightBuilder: (ctx, text, style) =>
                      _buildAyahWidget(ctx, text, style, answerText),
                ),
              ),
            ),
          // Quotation cards sourced from MCP — rendered verbatim, never sent to the LLM.
          ...message.quotations.map(
            (q) => QuotationCard(
              quotation: q,
              textColor: textColor,
              enableStreaming: shouldStream,
            ),
          ),
          context.hDivider(
            width: Get.width * 0.5,
            color: answerText.withValues(alpha: 0.08),
          ),
          // Copy / share action row.
          _buildActionButtons(context, ctrl, answerText),
        ],
      ),
    );
  }

  /// Copy and share icon buttons below the answer.
  Widget _buildActionButtons(
    BuildContext context,
    AiSearchController ctrl,
    Color tint,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _iconActionButton(
            context,
            svgPath: SvgPath.svgQuranCopy,
            tooltip: 'copyAnswer'.tr,
            tint: tint,
            onPressed: () => ctrl.copyAssistantAnswer(
              context,
              message.content,
              associatedQuestion,
              message.quotations,
            ),
          ),
          _iconActionButton(
            context,
            svgPath: SvgPath.svgHomeShare,
            tooltip: 'shareText'.tr,
            tint: tint,
            onPressed: () => ctrl.shareAssistantAnswer(
              message.content,
              associatedQuestion,
              message.quotations,
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconActionButton(
    BuildContext context, {
    required String svgPath,
    required String tooltip,
    required Color tint,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: CustomButton(
        height: 35,
        width: 35,
        onPressed: onPressed,
        svgPath: svgPath,
        isCustomSvgColor: true,
        horizontalPadding: 8,
        svgColor: tint.withValues(alpha: 0.6),
      ),
    );
  }

  /// Renders an inline Quran verse using the Uthmanic font at a larger size,
  /// set inside a lightly tinted container for visual separation.
  Widget _buildAyahWidget(
    BuildContext context,
    String text,
    TextStyle style,
    Color tint,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: style.copyWith(
          fontFamily: 'uthmanic2',
          fontSize: 22,
          height: 1.9,
          color: tint,
        ),
      ),
    );
  }
}

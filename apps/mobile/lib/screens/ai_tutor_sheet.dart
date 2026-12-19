import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../models/chat_message.dart';
import '../models/quick_tool.dart';
import '../providers/browser_provider.dart';
import '../providers/tutor_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/interactive_flashcards_sheet.dart';
import '../widgets/interactive_quiz_sheet.dart';
import '../screens/settings_screen.dart';

class AiTutorSheet extends StatefulWidget {
  const AiTutorSheet({super.key});

  @override
  State<AiTutorSheet> createState() => _AiTutorSheetState();
}

class _AiTutorSheetState extends State<AiTutorSheet> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final tutor = context.read<TutorProvider>();
    final settings = context.read<SettingsProvider>().settings;
    final browser = context.read<BrowserProvider>();

    _textController.clear();

    Map<String, String>? contextMap;
    if (browser.activeTab != null && !browser.activeTab!.isNewTab) {
      final extracted = await browser.extractPageContext();
      contextMap = extracted ??
          {
            'title': browser.activeTab!.title,
            'content': browser.activeTab!.peek,
          };
    }

    await tutor.sendMessage(
      text: text,
      settings: settings,
      pageContext: contextMap,
    );
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final tutor = context.watch<TutorProvider>();
    final settings = context.watch<SettingsProvider>();
    final browser = context.watch<BrowserProvider>();
    final p = AppTheme.of(context);

    final isDemoMode = settings.isDemoActive || tutor.lastResponseWasDemo;

    final providerLabel = settings.demoMode
        ? "Demo Mode"
        : (settings.aiProvider == 'openai'
            ? "OpenAI (GPT-4o Mini)"
            : "Gemini (2.5 Flash)");

    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: BoxDecoration(
        color: p.pane,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(top: BorderSide(color: p.line)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: p.lineStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 10),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDemoMode ? p.warn : p.ok,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "AI Tutor",
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: p.fg,
                      ),
                    ),
                  ],
                ),
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: InkWell(
                          onTap: () {
                            if (settings.demoMode) {
                              settings.toggleDemoMode();
                            } else {
                              settings.toggleAiProvider();
                            }
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: p.raised,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: p.line),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    providerLabel,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isDemoMode ? p.warn : p.fg,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.sync_alt,
                                  size: 12,
                                  color: isDemoMode ? p.warn : p.fg,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        icon: Icon(Icons.delete_outline, size: 20, color: p.fg3),
                        tooltip: "Clear Chat",
                        onPressed: () => tutor.clearChat(),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, size: 20, color: p.fg3),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (isDemoMode)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
              child: GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                borderRadius: 10,
                backgroundColor: p.warn.withValues(alpha: 0.1),
                border: Border.all(
                  color: p.warn.withValues(alpha: 0.35),
                ),
                child: Row(
                  children: [
                    Icon(Icons.bolt, size: 16, color: p.warn),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tutor.lastDemoReason ??
                            (settings.demoMode
                                ? "Demo Mode active (simulated local tutor)"
                                : "No API key connected — using Demo Mode"),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: p.fg,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SettingsScreen()),
                        );
                      },
                      child: Text(
                        "Settings",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: p.warn,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          if (browser.activeTab != null && !browser.activeTab!.isNewTab)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                borderRadius: 10,
                child: Row(
                  children: [
                    Icon(Icons.link, size: 16, color: p.ok),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        "Grounded in: ${browser.activeTab!.title}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: p.fg,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final data = await browser.extractPageContext();
                        if (data != null) {
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text("Synced context from: ${data['title']}"),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      child: Text(
                        "Sync",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: p.fg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          Divider(height: 1, color: p.line),

          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: tutor.messages.length + (tutor.isThinking ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == tutor.messages.length && tutor.isThinking) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      borderRadius: 12,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: p.accent),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            "Tutor is reasoning...",
                            style: TextStyle(
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                              color: p.fg2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final msg = tutor.messages[index];
                final isUser = msg.role == MessageRole.user;

                final hasFlashcards = !isUser &&
                    (msg.text.contains("Front:") || msg.text.contains("front:"));
                final hasQuiz = !isUser &&
                    (msg.text.contains("Question") || msg.text.contains("Answer:"));

                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.85,
                    ),
                    decoration: BoxDecoration(
                      color: isUser ? p.accent : p.card,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(14),
                        topRight: const Radius.circular(14),
                        bottomLeft: isUser ? const Radius.circular(14) : const Radius.circular(4),
                        bottomRight: isUser ? const Radius.circular(4) : const Radius.circular(14),
                      ),
                      border: isUser ? null : Border.all(color: p.line),
                    ),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MarkdownBody(
                          data: msg.text,
                          styleSheet: MarkdownStyleSheet.fromTheme(
                            Theme.of(context),
                          ).copyWith(
                            p: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 14,
                              height: 1.45,
                              color: isUser ? p.accentFg : p.fg,
                            ),
                          ),
                        ),
                        if (hasFlashcards) ...[
                          const SizedBox(height: 10),
                          ElevatedButton.icon(
                            onPressed: () {
                              final cards =
                                  InteractiveFlashcardsSheet.parseFromMarkdown(msg.text);
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                builder: (_) =>
                                    InteractiveFlashcardsSheet(flashcards: cards),
                              );
                            },
                            icon: const Icon(Icons.style, size: 16),
                            label: const Text("Open Interactive Flashcards"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: p.accent,
                              foregroundColor: p.accentFg,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                        if (hasQuiz) ...[
                          const SizedBox(height: 10),
                          ElevatedButton.icon(
                            onPressed: () {
                              final questions =
                                  InteractiveQuizSheet.parseFromMarkdown(msg.text);
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                builder: (_) =>
                                    InteractiveQuizSheet(questions: questions),
                              );
                            },
                            icon: const Icon(Icons.quiz, size: 16),
                            label: const Text("Take Interactive Quiz"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: p.accent,
                              foregroundColor: p.accentFg,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: QuickTool.defaultTools.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final tool = QuickTool.defaultTools[index];
                return ActionChip(
                  avatar: Icon(tool.icon, size: 14, color: p.fg),
                  label: Text(
                    tool.title,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: p.fg,
                    ),
                  ),
                  backgroundColor: p.card,
                  side: BorderSide(color: p.line),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  onPressed: () async {
                    final page = await browser.extractPageContext();
                    final title = page?['title'] ?? browser.activeTab?.title ?? "Page";
                    final content = page?['content'] ?? "";

                    await tutor.executeQuickTool(
                      toolType: tool.type,
                      title: title,
                      content: content,
                      settings: settings.settings,
                    );
                    _scrollToBottom();
                  },
                );
              },
            ),
          ),

          Container(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: p.isDark ? p.card : p.canvas,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.line),
                    ),
                    child: TextField(
                      controller: _textController,
                      onSubmitted: (_) => _sendMessage(),
                      style: TextStyle(fontSize: 14, color: p.fg),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        hintText: "Ask AI Tutor a question...",
                        hintStyle: TextStyle(fontSize: 13, color: p.fg3),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: tutor.isThinking ? null : _sendMessage,
                  icon: const Icon(Icons.arrow_upward, size: 20),
                  style: IconButton.styleFrom(
                    backgroundColor: p.accent,
                    foregroundColor: p.accentFg,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

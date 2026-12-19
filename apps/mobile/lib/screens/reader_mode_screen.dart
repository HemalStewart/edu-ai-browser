import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/browser_provider.dart';
import '../providers/tutor_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/glass_card.dart';

class ReaderModeScreen extends StatefulWidget {
  final VoidCallback onOpenAiTutor;

  const ReaderModeScreen({super.key, required this.onOpenAiTutor});

  @override
  State<ReaderModeScreen> createState() => _ReaderModeScreenState();
}

class _ReaderModeScreenState extends State<ReaderModeScreen> {
  String _selectedText = "";
  double _fontSize = 16.0;

  @override
  Widget build(BuildContext context) {
    final browser = context.watch<BrowserProvider>();
    final p = AppTheme.of(context);

    return Scaffold(
      backgroundColor: p.canvas,
      appBar: AppBar(
        backgroundColor: p.pane,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(color: p.line, height: 1),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "READER MODE",
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w800,
                color: p.fg3,
              ),
            ),
            Text(
              browser.readerTitle.isNotEmpty ? browser.readerTitle : "Reader View",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: p.fg,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.format_size, size: 20, color: p.fg),
            tooltip: "Adjust text size",
            onPressed: () {
              setState(() {
                _fontSize = _fontSize == 16.0 ? 18.0 : (_fontSize == 18.0 ? 20.0 : 16.0);
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.sync, size: 20, color: p.fg),
            tooltip: "Resync page text",
            onPressed: () => browser.toggleReaderMode(),
          ),
          IconButton(
            icon: Icon(Icons.close, size: 20, color: p.fg),
            tooltip: "Close Reader Mode",
            onPressed: () => browser.toggleReaderMode(),
          ),
        ],
      ),
      body: browser.readerLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: p.accent),
                  const SizedBox(height: 16),
                  Text("Extracting clean article content...", style: TextStyle(color: p.fg2)),
                ],
              ),
            )
          : Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (browser.readerHighlights.isNotEmpty) ...[
                        GlassCard(
                          padding: const EdgeInsets.all(14),
                          borderRadius: 12,
                          backgroundColor: p.raised,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.auto_awesome, color: p.fg, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    "KEY HIGHLIGHTS",
                                    style: TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1,
                                      color: p.fg,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ...browser.readerHighlights.take(3).map((h) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text("• ", style: TextStyle(fontWeight: FontWeight.w700, color: p.fg)),
                                        Expanded(
                                          child: Text(
                                            h,
                                            style: TextStyle(fontSize: 12, height: 1.35, color: p.fg2),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      SelectableRegion(
                        focusNode: FocusNode(),
                        selectionControls: materialTextSelectionControls,
                        onSelectionChanged: (selectedText) {
                          final text = selectedText?.plainText.trim() ?? '';
                          if (text.length > 5) {
                            setState(() {
                              _selectedText = text;
                            });
                          }
                        },
                        child: MarkdownBody(
                          data: browser.readerContent,
                          styleSheet: MarkdownStyleSheet.fromTheme(
                            Theme.of(context),
                          ).copyWith(
                            p: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: _fontSize,
                              height: 1.6,
                              color: p.fg,
                            ),
                            h1: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: _fontSize + 8,
                              fontWeight: FontWeight.w700,
                              color: p.fg,
                              height: 1.3,
                            ),
                            h2: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: _fontSize + 5,
                              fontWeight: FontWeight.w700,
                              color: p.fg,
                              height: 1.3,
                            ),
                            h3: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: _fontSize + 2,
                              fontWeight: FontWeight.w600,
                              color: p.fg,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (_selectedText.isNotEmpty)
                  Positioned(
                    bottom: 24,
                    left: 20,
                    right: 20,
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      borderRadius: 12,
                      backgroundColor: p.raised,
                      border: Border.all(color: p.lineStrong),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "SELECTED PASSAGE",
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: p.fg3,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '"$_selectedText"',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12, color: p.fg),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: () {
                              final textToExplain = _selectedText;
                              setState(() {
                                _selectedText = "";
                              });
                              widget.onOpenAiTutor();
                              final settings = context.read<SettingsProvider>().settings;
                              context.read<TutorProvider>().sendMessage(
                                    text: "Please explain this passage simply:\n\n\"$textToExplain\"",
                                    settings: settings,
                                    pageContext: {
                                      'title': browser.readerTitle,
                                      'content': browser.readerContent,
                                    },
                                  );
                            },
                            icon: const Icon(Icons.school, size: 16),
                            label: const Text("Explain This"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: p.accent,
                              foregroundColor: p.accentFg,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

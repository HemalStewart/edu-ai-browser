import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/browser_provider.dart';
import '../providers/settings_provider.dart';

class AddressBar extends StatefulWidget {
  final VoidCallback onReaderToggled;

  const AddressBar({
    super.key,
    required this.onReaderToggled,
  });

  @override
  State<AddressBar> createState() => _AddressBarState();
}

class _AddressBarState extends State<AddressBar> {
  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final browser = context.watch<BrowserProvider>();
    final active = browser.activeTab;
    if (!_focusNode.hasFocus && active != null) {
      if (active.isNewTab) {
        if (_controller.text.isNotEmpty) _controller.text = "";
      } else {
        if (_controller.text != active.url) {
          _controller.text = active.url;
        }
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      final settings = context.read<SettingsProvider>();
      context.read<BrowserProvider>().navigate(
            text,
            defaultEngine: settings.defaultSearchEngine,
          );
      _focusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final browser = context.watch<BrowserProvider>();
    final p = AppTheme.of(context);
    final activeTab = browser.activeTab;
    final isBookmarked = browser.isCurrentBookmarked();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (activeTab != null &&
            activeTab.loadingProgress > 0 &&
            activeTab.loadingProgress < 100)
          LinearProgressIndicator(
            value: activeTab.loadingProgress / 100.0,
            minHeight: 2.5,
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation<Color>(p.accent),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: p.isDark ? p.pane : p.canvas,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _focusNode.hasFocus ? p.lineStrong : p.line,
                      width: _focusNode.hasFocus ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      Icon(
                        activeTab?.isNewTab ?? true ? Icons.search : Icons.lock_outline,
                        size: 18,
                        color: p.fg3,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          focusNode: _focusNode,
                          onSubmitted: (_) => _submit(),
                          keyboardType: TextInputType.url,
                          textInputAction: TextInputAction.go,
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 13.5,
                            color: p.fg,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            hintText: "Search or enter educational URL...",
                            hintStyle: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 13,
                              color: p.fg3,
                            ),
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      if (_controller.text.isNotEmpty && _focusNode.hasFocus)
                        IconButton(
                          icon: Icon(Icons.cancel, size: 16, color: p.fg3),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          onPressed: () {
                            _controller.clear();
                          },
                        ),
                      if (!(activeTab?.isNewTab ?? true))
                        IconButton(
                          icon: Icon(
                            isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                            size: 20,
                            color: isBookmarked ? p.accent : p.fg3,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                          tooltip: isBookmarked ? "Remove bookmark" : "Add bookmark",
                          onPressed: () => browser.toggleBookmarkCurrent(),
                        ),
                    ],
                  ),
                ),
              ),
              if (!(activeTab?.isNewTab ?? true)) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: widget.onReaderToggled,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: browser.isReaderMode ? p.accent : p.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: browser.isReaderMode ? p.accent : p.line,
                      ),
                    ),
                    child: Icon(
                      Icons.chrome_reader_mode_outlined,
                      size: 18,
                      color: browser.isReaderMode ? p.accentFg : p.fg,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

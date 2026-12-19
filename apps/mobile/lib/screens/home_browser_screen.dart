import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../core/constants/demo_content.dart';
import '../core/theme/app_theme.dart';
import '../models/tab_session.dart';
import '../providers/browser_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/tab_strip_bar.dart';
import '../widgets/address_bar.dart';
import '../widgets/search_grid.dart';
import '../widgets/tabs_overview_sheet.dart';
import '../widgets/quick_tools_sheet.dart';
import '../widgets/glass_card.dart';
import 'reader_mode_screen.dart';
import 'ai_tutor_sheet.dart';
import 'library_screen.dart';
import 'history_screen.dart';
import 'bookmarks_screen.dart';
import 'settings_screen.dart';

class HomeBrowserScreen extends StatefulWidget {
  const HomeBrowserScreen({super.key});

  @override
  State<HomeBrowserScreen> createState() => _HomeBrowserScreenState();
}

class _HomeBrowserScreenState extends State<HomeBrowserScreen> {
  void _openAiTutor() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AiTutorSheet(),
    );
  }

  void _openTabsOverview() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const TabsOverviewSheet(),
    );
  }

  void _openQuickTools() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => QuickToolsSheet(
        onOpenAiTutor: _openAiTutor,
      ),
    );
  }

  Widget _buildOfflineFallback(BuildContext context, BrowserProvider browser) {
    final p = AppTheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          borderRadius: 16,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: p.warn.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.cloud_off_rounded,
                  color: p.warn,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Page Unreachable",
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: p.fg,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "This site couldn't be reached right now. You can retry or switch to an offline Demo Study Lesson.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 13,
                  color: p.fg3,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => browser.reload(),
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text("Retry"),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.fg,
                        side: BorderSide(color: p.line),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        browser.openDemoPage(DemoContent.demoPages.first);
                      },
                      icon: const Icon(Icons.menu_book_rounded, size: 18),
                      label: const Text("Demo Lesson"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: p.accent,
                        foregroundColor: p.accentFg,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final browser = context.watch<BrowserProvider>();
    final settingsProv = context.watch<SettingsProvider>();
    final p = AppTheme.of(context);
    final activeTab = browser.activeTab;

    return Scaffold(
      backgroundColor: p.canvas,
      body: SafeArea(
        child: Column(
          children: [
            TabStripBar(
              onOpenTabsGrid: _openTabsOverview,
            ),

            AddressBar(
              onReaderToggled: () => browser.toggleReaderMode(),
            ),

            Expanded(
              child: browser.isReaderMode
                  ? ReaderModeScreen(onOpenAiTutor: _openAiTutor)
                  : (activeTab == null || activeTab.isNewTab
                      ? const SearchGrid()
                      : (activeTab.status == TabStatus.error
                          ? _buildOfflineFallback(context, browser)
                          : (activeTab.controller != null
                              ? WebViewWidget(controller: activeTab.controller!)
                              : Center(child: CircularProgressIndicator(color: p.accent))))),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: p.pane,
          border: Border(
            top: BorderSide(color: p.line, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios_new, size: 17, color: p.fg),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    style: IconButton.styleFrom(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      minimumSize: const Size(34, 34),
                    ),
                    onPressed: () => browser.goBack(),
                    tooltip: "Back",
                  ),
                  IconButton(
                    icon: Icon(Icons.arrow_forward_ios, size: 17, color: p.fg),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    style: IconButton.styleFrom(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      minimumSize: const Size(34, 34),
                    ),
                    onPressed: () => browser.goForward(),
                    tooltip: "Forward",
                  ),
                  IconButton(
                    icon: Icon(Icons.refresh, size: 19, color: p.fg),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    style: IconButton.styleFrom(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      minimumSize: const Size(34, 34),
                    ),
                    onPressed: () => browser.reload(),
                    tooltip: "Reload",
                  ),
                ],
              ),

              InkWell(
                onTap: _openQuickTools,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: p.raised,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.line),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt, size: 15, color: p.warn),
                      const SizedBox(width: 4),
                      Text(
                        "Tools",
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: p.fg,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Flexible(
                child: ElevatedButton.icon(
                  onPressed: _openAiTutor,
                  icon: const Icon(Icons.auto_awesome, size: 15),
                  label: Text(
                    settingsProv.isDemoActive ? "Tutor · Demo" : "AI Tutor",
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: settingsProv.isDemoActive ? p.warn : p.accent,
                    foregroundColor: settingsProv.isDemoActive ? Colors.black : p.accentFg,
                    elevation: 0,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),

              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, color: p.fg, size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                color: p.card,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: p.line),
                ),
                onSelected: (val) {
                  switch (val) {
                    case 'library':
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LibraryScreen()),
                      );
                      break;
                    case 'bookmarks':
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const BookmarksScreen()),
                      );
                      break;
                    case 'history':
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const HistoryScreen()),
                      );
                      break;
                    case 'settings':
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsScreen()),
                      );
                      break;
                    case 'share':
                      if (activeTab != null && !activeTab.isNewTab) {
                        SharePlus.instance.share(
                          ShareParams(
                            text: activeTab.url,
                            subject: activeTab.title,
                          ),
                        );
                      }
                      break;
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'library',
                    child: Row(
                      children: [
                        Icon(Icons.local_library_outlined, size: 18, color: p.fg),
                        const SizedBox(width: 10),
                        Text("Study Library", style: TextStyle(color: p.fg)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'bookmarks',
                    child: Row(
                      children: [
                        Icon(Icons.bookmark_border, size: 18, color: p.fg),
                        const SizedBox(width: 10),
                        Text("Bookmarks", style: TextStyle(color: p.fg)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'history',
                    child: Row(
                      children: [
                        Icon(Icons.history, size: 18, color: p.fg),
                        const SizedBox(width: 10),
                        Text("History", style: TextStyle(color: p.fg)),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'share',
                    child: Row(
                      children: [
                        Icon(Icons.share_outlined, size: 18, color: p.fg),
                        const SizedBox(width: 10),
                        Text("Share Page", style: TextStyle(color: p.fg)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'settings',
                    child: Row(
                      children: [
                        Icon(Icons.settings_outlined, size: 18, color: p.fg),
                        const SizedBox(width: 10),
                        Text("Settings & AI", style: TextStyle(color: p.fg)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

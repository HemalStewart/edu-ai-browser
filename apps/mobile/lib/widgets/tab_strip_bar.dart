import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/browser_provider.dart';
import '../providers/settings_provider.dart';
import '../models/tab_session.dart';

class TabStripBar extends StatelessWidget {
  final VoidCallback onOpenTabsGrid;

  const TabStripBar({
    super.key,
    required this.onOpenTabsGrid,
  });

  @override
  Widget build(BuildContext context) {
    final browser = context.watch<BrowserProvider>();
    final settings = context.watch<SettingsProvider>();
    final p = AppTheme.of(context);

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: p.pane,
        border: Border(bottom: BorderSide(color: p.line, width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: browser.tabs.length,
              separatorBuilder: (context, index) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final tab = browser.tabs[index];
                final isActive = index == browser.activeTabIndex;

                return GestureDetector(
                  onTap: () => browser.selectTab(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    constraints: const BoxConstraints(minWidth: 96, maxWidth: 155),
                    decoration: BoxDecoration(
                      color: isActive ? p.raised : p.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isActive ? p.lineStrong : p.line,
                        width: isActive ? 1.3 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: tab.status == TabStatus.loading
                                ? p.warn
                                : tab.status == TabStatus.synced
                                    ? p.ok
                                    : (isActive ? p.accent : p.fg3),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            tab.title.isEmpty ? "New Tab" : tab.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 12,
                              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                              color: isActive ? p.fg : p.fg3,
                            ),
                          ),
                        ),
                        if (browser.tabs.length > 1) ...[
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => browser.closeTab(index),
                            child: Icon(
                              Icons.close,
                              size: 14,
                              color: p.fg3,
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
          const SizedBox(width: 6),
          IconButton(
            onPressed: () => browser.createTab(),
            icon: Icon(Icons.add, size: 20, color: p.fg),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            tooltip: "New Tab",
          ),
          IconButton(
            onPressed: onOpenTabsGrid,
            icon: Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.crop_square_rounded, size: 21, color: p.fg),
                Text(
                  "${browser.tabs.length}",
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: p.fg,
                  ),
                ),
              ],
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            tooltip: "Tabs overview",
          ),
          IconButton(
            onPressed: () => settings.toggleThemeMode(),
            icon: Icon(
              p.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              size: 19,
              color: p.fg,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            tooltip: p.isDark ? "Plain White Light Mode" : "OLED Dark Mode",
          ),
        ],
      ),
    );
  }
}

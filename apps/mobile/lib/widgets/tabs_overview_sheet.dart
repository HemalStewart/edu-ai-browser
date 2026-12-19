import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/browser_provider.dart';
import '../widgets/glass_card.dart';

class TabsOverviewSheet extends StatelessWidget {
  const TabsOverviewSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final browser = context.watch<BrowserProvider>();
    final p = AppTheme.of(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: p.pane,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(top: BorderSide(color: p.line)),
      ),
      child: Column(
        children: [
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
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Tabs (${browser.tabs.length})",
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: p.fg,
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  browser.createTab();
                  Navigator.pop(context);
                },
                icon: Icon(Icons.add, size: 18, color: p.fg),
                label: Text(
                  "New Tab",
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontWeight: FontWeight.w700,
                    color: p.fg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: browser.tabs.length,
              itemBuilder: (context, index) {
                final tab = browser.tabs[index];
                final isActive = index == browser.activeTabIndex;

                return GestureDetector(
                  onTap: () {
                    browser.selectTab(index);
                    Navigator.pop(context);
                  },
                  child: GlassCard(
                    padding: const EdgeInsets.all(12),
                    borderRadius: 12,
                    border: Border.all(
                      color: isActive ? p.accent : p.line,
                      width: isActive ? 1.8 : 1,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isActive ? p.accent : p.fg3,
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
                                  color: p.fg,
                                ),
                              ),
                            ),
                            if (browser.tabs.length > 1)
                              GestureDetector(
                                onTap: () => browser.closeTab(index),
                                child: Icon(Icons.close, size: 16, color: p.fg3),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tab.url.isEmpty || tab.url == "about:blank" ? "about:blank" : tab.url,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 10, color: p.fg3),
                        ),
                        const Spacer(),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: p.raised,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: p.line),
                          ),
                          child: Text(
                            tab.peek.isNotEmpty ? tab.peek : "Ready to explore",
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 10, color: p.fg2),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

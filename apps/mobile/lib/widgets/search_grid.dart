import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/demo_content.dart';
import '../core/theme/app_theme.dart';
import '../providers/browser_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/glass_card.dart';

class SearchGrid extends StatelessWidget {
  const SearchGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.of(context);
    final browser = context.read<BrowserProvider>();
    final settingsProv = context.watch<SettingsProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (settingsProv.isDemoActive) ...[
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              borderRadius: 10,
              backgroundColor: p.warn.withValues(alpha: 0.1),
              border: Border.all(
                color: p.warn.withValues(alpha: 0.35),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, color: p.warn, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      settingsProv.demoMode
                          ? "Demo Mode is ON — AI Tutor and offline study lessons work without a backend."
                          : "No AI backend key configured — AI Tutor runs in Demo Mode automatically.",
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: p.fg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 4),
          Text(
            "Where to learn?",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: p.fg,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Search or tap a portal to jump straight in",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 13.5,
              color: p.fg3,
            ),
          ),
          const SizedBox(height: 24),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.95,
            ),
            itemCount: AppConstants.searchEngines.length,
            itemBuilder: (context, index) {
              final engine = AppConstants.searchEngines[index];
              return GlassCard(
                onTap: () => browser.navigate(engine.url),
                padding: const EdgeInsets.all(12),
                borderRadius: 12,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: p.raised,
                        shape: BoxShape.circle,
                        border: Border.all(color: p.line),
                      ),
                      child: Center(
                        child: Icon(
                          _getEngineIcon(engine.iconKey),
                          color: p.fg,
                          size: 21,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      engine.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: p.fg,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 28),

          Row(
            children: [
              Icon(Icons.menu_book_rounded, size: 18, color: p.warn),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "DEMO STUDY LESSONS (OFFLINE READY)",
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: p.fg3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          SizedBox(
            height: 132,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: DemoContent.demoPages.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final page = DemoContent.demoPages[index];
                return SizedBox(
                  width: 230,
                  child: GlassCard(
                    onTap: () => browser.openDemoPage(page),
                    padding: const EdgeInsets.all(14),
                    borderRadius: 12,
                    border: Border.all(color: p.line),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: p.raised,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: p.line),
                              ),
                              child: Text(
                                page.category,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: p.fg,
                                ),
                              ),
                            ),
                            Icon(Icons.offline_pin_outlined, size: 16, color: p.ok),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              page.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: p.fg,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              page.summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 11,
                                color: p.fg3,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 28),

          Row(
            children: [
              Icon(Icons.explore_outlined, size: 18, color: p.fg),
              const SizedBox(width: 8),
              Text(
                "DISCOVERY DECK",
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: p.fg3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: AppConstants.discoveryDeck.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final card = AppConstants.discoveryDeck[index];

              return GlassCard(
                onTap: () => browser.navigate(card['url']!),
                padding: const EdgeInsets.all(14),
                borderRadius: 12,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: p.raised,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: p.line),
                      ),
                      child: Text(
                        card['label']!,
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: p.fg,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            card['title']!,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: p.fg,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            card['description']!,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 12,
                              color: p.fg3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios, size: 14, color: p.fg3),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  IconData _getEngineIcon(String key) {
    switch (key) {
      case 'google':
        return Icons.language;
      case 'bing':
        return Icons.search;
      case 'duckduckgo':
        return Icons.privacy_tip_outlined;
      case 'wikipedia':
        return Icons.menu_book_outlined;
      case 'perplexity':
        return Icons.auto_awesome_outlined;
      default:
        return Icons.public;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/browser_provider.dart';
import '../widgets/glass_card.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final browser = context.watch<BrowserProvider>();
    final p = AppTheme.of(context);

    return Scaffold(
      backgroundColor: p.canvas,
      appBar: AppBar(
        title: const Text("Saved Bookmarks"),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(color: p.line, height: 1),
        ),
      ),
      body: browser.bookmarks.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bookmark_border, size: 48, color: p.fg3),
                    const SizedBox(height: 12),
                    Text(
                      "No bookmarks yet",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.fg),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Tap the bookmark icon in the address bar to save pages.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: p.fg3),
                    ),
                  ],
                ),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
              ),
              itemCount: browser.bookmarks.length,
              itemBuilder: (context, index) {
                final b = browser.bookmarks[index];

                return GlassCard(
                  onTap: () {
                    browser.navigate(b.url);
                    Navigator.pop(context);
                  },
                  padding: const EdgeInsets.all(14),
                  borderRadius: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: p.raised,
                              shape: BoxShape.circle,
                              border: Border.all(color: p.line),
                            ),
                            child: Icon(Icons.bookmark, size: 17, color: p.fg),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, size: 16, color: p.fg3),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                            onPressed: () => browser.removeBookmark(b.id),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.title.isEmpty ? b.url : b.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: p.fg,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            b.url,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 10, color: p.fg3),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

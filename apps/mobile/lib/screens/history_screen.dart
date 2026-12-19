import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/browser_provider.dart';
import '../widgets/glass_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final browser = context.watch<BrowserProvider>();
    final p = AppTheme.of(context);

    final filtered = browser.history.where((h) {
      if (_searchQuery.isEmpty) return true;
      return h.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          h.url.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: p.canvas,
      appBar: AppBar(
        title: const Text("Browsing History"),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(color: p.line, height: 1),
        ),
        actions: [
          if (browser.history.isNotEmpty)
            IconButton(
              icon: Icon(Icons.delete_sweep_outlined, color: p.fg),
              tooltip: "Clear All History",
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: p.card,
                    title: Text("Clear History", style: TextStyle(color: p.fg)),
                    content: Text(
                      "Are you sure you want to delete all browsing history?",
                      style: TextStyle(color: p.fg2),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text("Cancel", style: TextStyle(color: p.fg3)),
                      ),
                      TextButton(
                        onPressed: () {
                          browser.clearHistory();
                          Navigator.pop(ctx);
                        },
                        style: TextButton.styleFrom(foregroundColor: p.danger),
                        child: const Text("Clear All"),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              style: TextStyle(color: p.fg, fontSize: 13),
              decoration: InputDecoration(
                hintText: "Search history...",
                prefixIcon: Icon(Icons.search, size: 20, color: p.fg3),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history, size: 48, color: p.fg3),
                        const SizedBox(height: 12),
                        Text(
                          "No history found",
                          style: TextStyle(fontSize: 16, color: p.fg3),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      final dateStr =
                          DateFormat('MMM d, h:mm a').format(item.timestamp);

                      return GlassCard(
                        onTap: () {
                          browser.navigate(item.url);
                          Navigator.pop(context);
                        },
                        padding: const EdgeInsets.all(12),
                        borderRadius: 10,
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: p.raised,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: p.line),
                              ),
                              child: Icon(Icons.language, size: 18, color: p.fg),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title.isEmpty ? item.url : item.title,
                                    maxLines: 1,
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
                                    item.url,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 11, color: p.fg3),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              dateStr,
                              style: TextStyle(fontSize: 10, color: p.fg3),
                            ),
                          ],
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

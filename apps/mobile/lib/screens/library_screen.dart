import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../providers/library_provider.dart';
import '../providers/browser_provider.dart';
import '../widgets/glass_card.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final browser = context.watch<BrowserProvider>();
    final p = AppTheme.of(context);
    final activeTab = browser.activeTab;

    return Scaffold(
      backgroundColor: p.canvas,
      appBar: AppBar(
        title: const Text("Study Library & Learning Path"),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(color: p.line, height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (activeTab != null && !activeTab.isNewTab) ...[
              GlassCard(
                borderRadius: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "NOW BROWSING",
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                        color: p.fg3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      activeTab.title,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: p.fg,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activeTab.peek.isNotEmpty
                          ? activeTab.peek
                          : "Tap 'Read Page' in AI Tutor to sync context.",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: p.fg2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            GlassCard(
              borderRadius: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "STUDY SESSION TOGGLES",
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                      color: p.fg3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text("Focus Mode",
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.fg)),
                    subtitle: Text("Hide non-essential distractions",
                        style: TextStyle(fontSize: 12, color: p.fg3)),
                    value: library.focusMode,
                    onChanged: (_) => library.toggleFocusMode(),
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text("Inline Notes",
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.fg)),
                    subtitle: Text("Enable contextual annotations on pages",
                        style: TextStyle(fontSize: 12, color: p.fg3)),
                    value: library.notesEnabled,
                    onChanged: (_) => library.toggleNotes(),
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text("AI Auto-Sync",
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.fg)),
                    subtitle: Text("Keep AI Tutor updated with current page text",
                        style: TextStyle(fontSize: 12, color: p.fg3)),
                    value: library.aiSyncEnabled,
                    onChanged: (_) => library.toggleAiSync(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            GlassCard(
              borderRadius: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "PATH BUILDER",
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                          color: p.fg3,
                        ),
                      ),
                      Text(
                        "${library.learningPath.progress}% Complete",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: p.ok,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    library.learningPath.goal,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.fg),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    library.learningPath.timeline,
                    style: TextStyle(fontSize: 12, color: p.fg3),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: library.learningPath.progress / 100.0,
                      minHeight: 7,
                      backgroundColor: p.raised,
                      valueColor: AlwaysStoppedAnimation<Color>(p.ok),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Today's Study Checklist",
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.fg),
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(library.learningPath.tasks.length, (index) {
                    final task = library.learningPath.tasks[index];
                    return CheckboxListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        task.label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: p.fg,
                          decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      subtitle: Text(task.detail, style: TextStyle(fontSize: 11, color: p.fg3)),
                      value: task.isCompleted,
                      activeColor: p.accent,
                      checkColor: p.accentFg,
                      onChanged: (_) => library.toggleTask(index),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 20),

            GlassCard(
              borderRadius: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "ACADEMIC INTEGRITY",
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                      color: p.warn,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...AppConstants.complianceFeatures.map((c) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: p.warn.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                c['status']!,
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: p.warn,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c['title']!,
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.fg),
                                  ),
                                  Text(
                                    c['description']!,
                                    style: TextStyle(fontSize: 11, color: p.fg3),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

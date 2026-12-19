import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../widgets/glass_card.dart';

class FlashcardItem {
  final String front;
  final String back;

  const FlashcardItem({required this.front, required this.back});
}

class InteractiveFlashcardsSheet extends StatefulWidget {
  final List<FlashcardItem> flashcards;

  const InteractiveFlashcardsSheet({
    super.key,
    required this.flashcards,
  });

  @override
  State<InteractiveFlashcardsSheet> createState() =>
      _InteractiveFlashcardsSheetState();

  static List<FlashcardItem> parseFromMarkdown(String text) {
    final List<FlashcardItem> items = [];
    final lines = text.split('\n');
    String currentFront = '';
    String currentBack = '';

    for (var line in lines) {
      final trimmed = line.trim();
      final frontMatch = RegExp(r'^(?:\*\*)?Front:?(?:\*\*)?\s*(.*)', caseSensitive: false)
          .firstMatch(trimmed);
      final backMatch = RegExp(r'^(?:\*\*)?Back:?(?:\*\*)?\s*(.*)', caseSensitive: false)
          .firstMatch(trimmed);

      if (frontMatch != null) {
        if (currentFront.isNotEmpty && currentBack.isNotEmpty) {
          items.add(FlashcardItem(front: currentFront, back: currentBack));
          currentBack = '';
        }
        currentFront = frontMatch.group(1)?.replaceAll('*', '').trim() ?? '';
      } else if (backMatch != null) {
        currentBack = backMatch.group(1)?.replaceAll('*', '').trim() ?? '';
      }
    }

    if (currentFront.isNotEmpty && currentBack.isNotEmpty) {
      items.add(FlashcardItem(front: currentFront, back: currentBack));
    }

    if (items.isEmpty) {
      for (var line in lines) {
        if (line.contains('|') && line.toLowerCase().contains('front:')) {
          final parts = line.split('|');
          if (parts.length >= 2) {
            final f = parts[0].replaceAll(RegExp(r'front:?', caseSensitive: false), '').replaceAll('*', '').trim();
            final b = parts[1].replaceAll(RegExp(r'back:?', caseSensitive: false), '').replaceAll('*', '').trim();
            if (f.isNotEmpty && b.isNotEmpty) {
              items.add(FlashcardItem(front: f, back: b));
            }
          }
        }
      }
    }

    return items;
  }
}

class _InteractiveFlashcardsSheetState
    extends State<InteractiveFlashcardsSheet> {
  int _currentIndex = 0;
  bool _isFlipped = false;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.of(context);
    final total = widget.flashcards.length;

    if (total == 0) {
      return Container(
        padding: const EdgeInsets.all(24),
        child: Text("No flashcards found in this message.", style: TextStyle(color: p.fg)),
      );
    }

    final card = widget.flashcards[_currentIndex];

    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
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
                "Flashcards (${_currentIndex + 1}/$total)",
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: p.fg,
                ),
              ),
              IconButton(
                icon: Icon(Icons.close, color: p.fg3),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _isFlipped = !_isFlipped;
                });
              },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: GlassCard(
                  key: ValueKey(_isFlipped),
                  borderRadius: 14,
                  backgroundColor: _isFlipped ? p.raised : p.card,
                  border: Border.all(
                    color: _isFlipped ? p.ok.withValues(alpha: 0.6) : p.lineStrong,
                    width: 1.5,
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: _isFlipped ? p.ok.withValues(alpha: 0.14) : p.raised,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _isFlipped ? p.ok.withValues(alpha: 0.4) : p.line,
                              ),
                            ),
                            child: Text(
                              _isFlipped ? "ANSWER / EXPLANATION" : "QUESTION / CONCEPT",
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                                color: _isFlipped ? p.ok : p.fg,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            _isFlipped ? card.back : card.front,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: p.fg,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            "Tap card to flip",
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 11,
                              color: p.fg3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(
                onPressed: _currentIndex > 0
                    ? () {
                        setState(() {
                          _currentIndex--;
                          _isFlipped = false;
                        });
                      }
                    : null,
                icon: const Icon(Icons.arrow_back, size: 16),
                label: const Text("Previous"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: p.fg,
                  side: BorderSide(color: p.line),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _currentIndex < total - 1
                    ? () {
                        setState(() {
                          _currentIndex++;
                          _isFlipped = false;
                        });
                      }
                    : null,
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: const Text("Next"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: p.accent,
                  foregroundColor: p.accentFg,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

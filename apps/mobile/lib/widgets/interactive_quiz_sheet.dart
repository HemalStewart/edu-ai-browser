import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../widgets/glass_card.dart';

class QuizQuestion {
  final String question;
  final List<String> options;
  final String answer;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.answer,
  });
}

class InteractiveQuizSheet extends StatefulWidget {
  final List<QuizQuestion> questions;

  const InteractiveQuizSheet({super.key, required this.questions});

  @override
  State<InteractiveQuizSheet> createState() => _InteractiveQuizSheetState();

  static List<QuizQuestion> parseFromMarkdown(String text) {
    final List<QuizQuestion> questions = [];
    final lines = text.split('\n');

    String currentQuestion = '';
    List<String> currentOptions = [];
    String currentAnswer = '';

    for (var line in lines) {
      final trimmed = line.trim();

      final qMatch = RegExp(r'^(?:(?:\d+\.|\#\#\# Question \d+:?))\s*(.*)', caseSensitive: false)
          .firstMatch(trimmed);
      final optMatch = RegExp(r'^(?:[-*]\s*)?[a-dA-D][\)\.]\s*(.*)').firstMatch(trimmed);
      final ansMatch = RegExp(r'^(?:\*\*)?Answer:?(?:\*\*)?\s*([a-dA-D])', caseSensitive: false)
          .firstMatch(trimmed);

      if (qMatch != null) {
        if (currentQuestion.isNotEmpty && currentOptions.isNotEmpty) {
          questions.add(QuizQuestion(
            question: currentQuestion,
            options: List.from(currentOptions),
            answer: currentAnswer,
          ));
          currentOptions.clear();
          currentAnswer = '';
        }
        currentQuestion = qMatch.group(1)?.trim() ?? '';
      } else if (optMatch != null) {
        currentOptions.add(trimmed);
      } else if (ansMatch != null) {
        currentAnswer = ansMatch.group(1)?.toUpperCase() ?? '';
      }
    }

    if (currentQuestion.isNotEmpty && currentOptions.isNotEmpty) {
      questions.add(QuizQuestion(
        question: currentQuestion,
        options: currentOptions,
        answer: currentAnswer,
      ));
    }

    return questions;
  }
}

class _InteractiveQuizSheetState extends State<InteractiveQuizSheet> {
  final Map<int, int> _selectedOptions = {};
  bool _submitted = false;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.of(context);
    final total = widget.questions.length;

    int score = 0;
    if (_submitted) {
      for (int i = 0; i < total; i++) {
        final q = widget.questions[i];
        final selectedIndex = _selectedOptions[i];
        if (selectedIndex != null && selectedIndex < q.options.length) {
          final optText = q.options[selectedIndex].toUpperCase();
          if (q.answer.isNotEmpty && optText.contains(q.answer)) {
            score++;
          }
        }
      }
    }

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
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
                "Interactive Quiz ($total Questions)",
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
          if (_submitted) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.ok.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.ok.withValues(alpha: 0.45)),
              ),
              child: Row(
                children: [
                  Icon(Icons.emoji_events, color: p.ok, size: 28),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Quiz Completed!",
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: p.fg),
                      ),
                      Text(
                        "Your Score: $score / $total (${((score / total) * 100).round()}%)",
                        style: TextStyle(fontSize: 12, color: p.fg2),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              itemCount: total,
              separatorBuilder: (context, index) => const SizedBox(height: 14),
              itemBuilder: (context, qIndex) {
                final q = widget.questions[qIndex];
                final selected = _selectedOptions[qIndex];

                return GlassCard(
                  borderRadius: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${qIndex + 1}. ${q.question}",
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: p.fg,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(q.options.length, (optIndex) {
                        final option = q.options[optIndex];
                        final isSelected = selected == optIndex;
                        Color? optionColor;

                        if (_submitted) {
                          final isCorrect = q.answer.isNotEmpty &&
                              option.toUpperCase().contains(q.answer);
                          if (isCorrect) {
                            optionColor = p.ok.withValues(alpha: 0.16);
                          } else if (isSelected) {
                            optionColor = p.danger.withValues(alpha: 0.16);
                          }
                        }

                        return InkWell(
                          onTap: _submitted
                              ? null
                              : () {
                                  setState(() {
                                    _selectedOptions[qIndex] = optIndex;
                                  });
                                },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: optionColor ?? (isSelected ? p.raised : Colors.transparent),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected ? p.accent : p.line,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_off,
                                  size: 18,
                                  color: isSelected ? p.accent : p.fg3,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    option,
                                    style: TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: 13,
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                                      color: p.fg,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  _submitted = !_submitted;
                  if (!_submitted) _selectedOptions.clear();
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: p.accent,
                foregroundColor: p.accentFg,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(
                _submitted ? "Retake Quiz" : "Submit Answers",
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

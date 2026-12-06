import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/core/constants/demo_content.dart';
import 'package:mobile/core/utils/text_helpers.dart';
import 'package:mobile/models/user_settings.dart';
import 'package:mobile/models/learning_path.dart';
import 'package:mobile/models/chat_message.dart';
import 'package:mobile/services/ai_service.dart';
import 'package:mobile/widgets/interactive_flashcards_sheet.dart';
import 'package:mobile/widgets/interactive_quiz_sheet.dart';

void main() {
  group('TextHelpers Tests', () {
    test('formatUrlLabel extracts host without www', () {
      expect(TextHelpers.formatUrlLabel('https://www.google.com/search?q=test'), 'google.com');
      expect(TextHelpers.formatUrlLabel('https://react.dev/learn'), 'react.dev');
      expect(TextHelpers.formatUrlLabel('about:blank'), 'New Tab');
      expect(TextHelpers.formatUrlLabel(''), 'New Tab');
    });

    test('deriveHighlights extracts top scored sentences', () {
      const text =
          "React is a library for web and native user interfaces. "
          "It lets you build user interfaces out of individual pieces called components. "
          "Components can be combined and nested to build entire applications with rich state.";
      final highlights = TextHelpers.deriveHighlights(text);
      expect(highlights, isNotEmpty);
    });
  });

  group('Models Serialization Tests', () {
    test('UserSettings serialization & deserialization with demoMode', () {
      final settings = UserSettings(
        geminiApiKey: 'test-key-123',
        defaultSearchEngine: 'duckduckgo',
        aiProvider: 'openai',
        integrityMode: true,
        demoMode: true,
      );

      final json = settings.toJson();
      final restored = UserSettings.fromJson(json);

      expect(restored.geminiApiKey, 'test-key-123');
      expect(restored.defaultSearchEngine, 'duckduckgo');
      expect(restored.aiProvider, 'openai');
      expect(restored.integrityMode, true);
      expect(restored.demoMode, true);
      expect(restored.isDemoActive, true);
    });

    test('UserSettings isDemoActive reflects missing API key or manual demoMode', () {
      final emptySettings = UserSettings();
      expect(emptySettings.hasActiveApiKey, false);
      expect(emptySettings.isDemoActive, true);

      final liveSettings = UserSettings(
        aiProvider: 'gemini',
        geminiApiKey: 'valid-key',
        demoMode: false,
      );
      expect(liveSettings.hasActiveApiKey, true);
      expect(liveSettings.isDemoActive, false);
    });

    test('LearningPath serialization & progress calculation', () {
      final path = LearningPath.defaultPath();
      expect(path.tasks.length, 3);
      final json = path.toJson();
      final restored = LearningPath.fromJson(json);
      expect(restored.goal, path.goal);
      expect(restored.tasks.length, 3);
    });

    test('ChatMessage json conversion', () {
      final msg = ChatMessage(
        id: 'msg-1',
        role: MessageRole.ai,
        text: 'Test reply',
        contextTitle: 'React Docs',
      );
      final json = msg.toJson();
      final restored = ChatMessage.fromJson(json);
      expect(restored.id, 'msg-1');
      expect(restored.role, MessageRole.ai);
      expect(restored.text, 'Test reply');
      expect(restored.contextTitle, 'React Docs');
    });
  });

  group('Interactive Parser Tests', () {
    test('InteractiveFlashcardsSheet parses markdown flashcards', () {
      const md = """
Here are your flashcards:
Front: React Hook
Back: Special function that lets you use state and other React features.

Front: Virtual DOM
Back: In-memory representation of real DOM elements kept in sync by ReactDOM.
""";
      final cards = InteractiveFlashcardsSheet.parseFromMarkdown(md);
      expect(cards.length, 2);
      expect(cards[0].front, 'React Hook');
      expect(cards[0].back, 'Special function that lets you use state and other React features.');
      expect(cards[1].front, 'Virtual DOM');
    });

    test('InteractiveQuizSheet parses markdown quiz questions', () {
      const md = """
1. What is the primary purpose of useEffect?
a) Manage component styling
b) Synchronize with an external system
c) Cache values between renders
d) Directly mutate the DOM
Answer: B

2. Which hook holds mutable state?
a) useState
b) useMemo
c) useCallback
d) useId
Answer: A
""";
      final questions = InteractiveQuizSheet.parseFromMarkdown(md);
      expect(questions.length, 2);
      expect(questions[0].question, 'What is the primary purpose of useEffect?');
      expect(questions[0].options.length, 4);
      expect(questions[0].answer, 'B');
      expect(questions[1].answer, 'A');
    });
  });

  group('Demo Mode & Offline Content Tests', () {
    test('AiService falls back to demo mode when no API key is configured', () async {
      final ai = AiService(demoDelay: Duration.zero);
      final settings = UserSettings(demoMode: false, geminiApiKey: '');

      final result = await ai.sendMessageWithStatus(
        history: const [],
        prompt: 'Generate a 5-question multiple choice quiz',
        settings: settings,
        pageContext: {'title': 'Introduction to Neural Networks', 'content': 'backpropagation'},
      );

      expect(result.isDemo, true);
      expect(result.demoReason, contains('No Gemini API key'));
      final parsedQuiz = InteractiveQuizSheet.parseFromMarkdown(result.text);
      expect(parsedQuiz.length, 5);
    });

    test('AiService falls back to demo mode when backend is unreachable', () async {
      final failingClient = MockClient((_) async {
        throw Exception('Network unreachable');
      });
      final ai = AiService(httpClient: failingClient, demoDelay: Duration.zero);
      final settings = UserSettings(
        demoMode: false,
        aiProvider: 'gemini',
        geminiApiKey: 'fake-key-for-test',
      );

      final result = await ai.sendMessageWithStatus(
        history: const [],
        prompt: 'Create flashcards',
        settings: settings,
        pageContext: {'title': 'Cellular Respiration & ATP', 'content': 'glycolysis'},
      );

      expect(result.isDemo, true);
      expect(result.demoReason, contains('offline'));
      final parsedCards = InteractiveFlashcardsSheet.parseFromMarkdown(result.text);
      expect(parsedCards.length, 5);
    });

    test('AiService uses live backend when available and returns isDemo false', () async {
      final okClient = MockClient((_) async {
        return http.Response(
          '{"candidates":[{"content":{"parts":[{"text":"Live AI reply"}]}}]}',
          200,
        );
      });
      final ai = AiService(httpClient: okClient, demoDelay: Duration.zero);
      final settings = UserSettings(
        demoMode: false,
        aiProvider: 'gemini',
        geminiApiKey: 'valid-key',
      );

      final result = await ai.sendMessageWithStatus(
        history: const [],
        prompt: 'Hello',
        settings: settings,
      );

      expect(result.isDemo, false);
      expect(result.text, 'Live AI reply');
    });

    test('DemoContent resolves demo pages and generates valid HTML', () {
      final page = DemoContent.findByUrl('edu://demo/react-hooks');
      expect(page, isNotNull);
      expect(page!.title, 'React Hooks & State Guide');
      expect(page.toHtml(), contains('<h1>React Hooks & State Guide</h1>'));
    });
  });
}

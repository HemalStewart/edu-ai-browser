import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';
import '../models/user_settings.dart';
import '../core/utils/text_helpers.dart';

class AiResponse {
  final String text;
  final bool isDemo;
  final String? demoReason;

  const AiResponse({
    required this.text,
    this.isDemo = false,
    this.demoReason,
  });
}

class AiService {
  static const String _defaultGeminiModel = 'gemini-2.5-flash';
  static const String _defaultOpenAiModel = 'gpt-4o-mini';

  final http.Client? _httpClient;
  final Duration demoDelay;

  AiService({
    http.Client? httpClient,
    this.demoDelay = const Duration(milliseconds: 450),
  }) : _httpClient = httpClient;

  Future<String> sendMessage({
    required List<ChatMessage> history,
    required String prompt,
    required UserSettings settings,
    Map<String, String>? pageContext,
    bool forceIntegrity = false,
  }) async {
    final result = await sendMessageWithStatus(
      history: history,
      prompt: prompt,
      settings: settings,
      pageContext: pageContext,
      forceIntegrity: forceIntegrity,
    );
    return result.text;
  }

  Future<AiResponse> sendMessageWithStatus({
    required List<ChatMessage> history,
    required String prompt,
    required UserSettings settings,
    Map<String, String>? pageContext,
    bool forceIntegrity = false,
  }) async {
    final isIntegrity = settings.integrityMode || forceIntegrity;

    // 1. Explicit Demo Mode enabled by user
    if (settings.demoMode) {
      return _buildDemoResponse(
        prompt: prompt,
        pageContext: pageContext,
        integrityMode: isIntegrity,
        reason: 'Demo Mode enabled',
      );
    }

    final isGemini = settings.aiProvider == 'gemini';
    final apiKey = isGemini ? settings.geminiApiKey.trim() : settings.openAiApiKey.trim();

    // 2. Backend / API key not configured -> Seamless Demo Mode fallback
    if (apiKey.isEmpty) {
      return _buildDemoResponse(
        prompt: prompt,
        pageContext: pageContext,
        integrityMode: isIntegrity,
        reason: 'No ${isGemini ? "Gemini" : "OpenAI"} API key configured',
      );
    }

    String systemInstruction = "";
    if (isIntegrity) {
      systemInstruction =
          "You are an educational AI tutor operating in Academic Integrity Mode. "
          "Do not give direct answers or write homework solutions directly. "
          "Instead, explain concepts step-by-step, use analogies, ask guiding questions, "
          "and help the student think through the solution themselves.\n\n";
    }

    String contextualPrompt = prompt;
    if (pageContext != null &&
        pageContext['content'] != null &&
        pageContext['content']!.isNotEmpty) {
      final title = pageContext['title'] ?? 'Current Page';
      final content = pageContext['content']!;
      final truncated = content.length > 10000 ? content.substring(0, 10000) : content;
      contextualPrompt =
          "${systemInstruction}Context from current page ($title):\n$truncated\n\nStudent Question / Instruction:\n$prompt";
    } else if (systemInstruction.isNotEmpty) {
      contextualPrompt = "$systemInstruction$prompt";
    }

    // 3. Try live backend, fall back to Demo Mode if unreachable / disconnected
    if (isGemini) {
      return _callGemini(
        history: history,
        finalPrompt: contextualPrompt,
        rawPrompt: prompt,
        settings: settings,
        pageContext: pageContext,
        integrityMode: isIntegrity,
      );
    } else {
      return _callOpenAi(
        history: history,
        finalPrompt: contextualPrompt,
        rawPrompt: prompt,
        settings: settings,
        pageContext: pageContext,
        integrityMode: isIntegrity,
      );
    }
  }

  Future<AiResponse> _callGemini({
    required List<ChatMessage> history,
    required String finalPrompt,
    required String rawPrompt,
    required UserSettings settings,
    Map<String, String>? pageContext,
    required bool integrityMode,
  }) async {
    final apiKey = settings.geminiApiKey.trim();
    final model = settings.geminiModel.isNotEmpty
        ? settings.geminiModel
        : _defaultGeminiModel;

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey',
    );

    final contents = <Map<String, dynamic>>[];

    for (final msg in history) {
      if (msg.role == MessageRole.user) {
        contents.add({
          "role": "user",
          "parts": [
            {"text": msg.text}
          ]
        });
      } else if (msg.role == MessageRole.ai) {
        contents.add({
          "role": "model",
          "parts": [
            {"text": msg.text}
          ]
        });
      }
    }

    contents.add({
      "role": "user",
      "parts": [
        {"text": finalPrompt}
      ]
    });

    try {
      final client = _httpClient ?? http.Client();
      final response = await client
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({"contents": contents}),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final candidates = data['candidates'] as List?;
        if (candidates != null && candidates.isNotEmpty) {
          final parts = candidates[0]['content']?['parts'] as List?;
          if (parts != null && parts.isNotEmpty) {
            return AiResponse(
              text: parts[0]['text'] as String? ?? "No response generated.",
              isDemo: false,
            );
          }
        }
        return const AiResponse(
          text: "I received an empty response from the AI.",
          isDemo: false,
        );
      } else {
        return _buildDemoResponse(
          prompt: rawPrompt,
          pageContext: pageContext,
          integrityMode: integrityMode,
          reason: 'Gemini backend returned ${response.statusCode}',
        );
      }
    } catch (_) {
      return _buildDemoResponse(
        prompt: rawPrompt,
        pageContext: pageContext,
        integrityMode: integrityMode,
        reason: 'Backend unreachable (offline)',
      );
    }
  }

  Future<AiResponse> _callOpenAi({
    required List<ChatMessage> history,
    required String finalPrompt,
    required String rawPrompt,
    required UserSettings settings,
    Map<String, String>? pageContext,
    required bool integrityMode,
  }) async {
    final apiKey = settings.openAiApiKey.trim();
    final model = settings.openAiModel.isNotEmpty
        ? settings.openAiModel
        : _defaultOpenAiModel;

    final url = Uri.parse('https://api.openai.com/v1/chat/completions');

    final messages = <Map<String, dynamic>>[];
    for (final msg in history) {
      if (msg.role == MessageRole.user) {
        messages.add({"role": "user", "content": msg.text});
      } else if (msg.role == MessageRole.ai) {
        messages.add({"role": "assistant", "content": msg.text});
      }
    }
    messages.add({"role": "user", "content": finalPrompt});

    try {
      final client = _httpClient ?? http.Client();
      final response = await client
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode({
              "model": model,
              "messages": messages,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final choices = data['choices'] as List?;
        if (choices != null && choices.isNotEmpty) {
          return AiResponse(
            text: choices[0]['message']?['content'] as String? ??
                "No response generated.",
            isDemo: false,
          );
        }
        return const AiResponse(
          text: "I received an empty response from OpenAI.",
          isDemo: false,
        );
      } else {
        return _buildDemoResponse(
          prompt: rawPrompt,
          pageContext: pageContext,
          integrityMode: integrityMode,
          reason: 'OpenAI backend returned ${response.statusCode}',
        );
      }
    } catch (_) {
      return _buildDemoResponse(
        prompt: rawPrompt,
        pageContext: pageContext,
        integrityMode: integrityMode,
        reason: 'Backend unreachable (offline)',
      );
    }
  }

  Future<AiResponse> _buildDemoResponse({
    required String prompt,
    Map<String, String>? pageContext,
    required bool integrityMode,
    required String reason,
  }) async {
    if (demoDelay > Duration.zero) {
      await Future.delayed(demoDelay);
    }

    final lower = prompt.toLowerCase();
    final pageTitle = (pageContext?['title'] ?? '').trim();
    final pageContent = (pageContext?['content'] ?? '').trim();
    final topic = pageTitle.isNotEmpty ? pageTitle : 'Modern Web & Study Concepts';
    final highlights = pageContent.isNotEmpty
        ? TextHelpers.deriveHighlights(pageContent)
        : <String>[];

    String body;

    if (lower.contains('quiz') || lower.contains('multiple choice')) {
      body = _demoQuiz(topic, pageContent);
    } else if (lower.contains('flashcard')) {
      body = _demoFlashcards(topic, pageContent);
    } else if (lower.contains('summary') || lower.contains('summarize')) {
      body = _demoSummary(topic, pageContent, highlights);
    } else if (lower.contains('key point') ||
        lower.contains('takeaway') ||
        lower.contains('checklist')) {
      body = _demoKeyPoints(topic, highlights);
    } else if (lower.contains('explain') || lower.contains('passage')) {
      body = _demoExplain(prompt, topic, integrityMode);
    } else if (lower.contains('overview') || lower.contains('high-yield')) {
      body = _demoOverview(topic, highlights);
    } else {
      body = _demoChatReply(prompt, topic, pageContent, highlights, integrityMode);
    }

    final footer =
        "\n\n---\n*Demo Mode active ($reason). Connect an API key in Settings for live AI.*";

    return AiResponse(
      text: "$body$footer",
      isDemo: true,
      demoReason: reason,
    );
  }

  String _demoSummary(String topic, String content, List<String> highlights) {
    final excerpt = highlights.isNotEmpty
        ? highlights.take(3).map((h) => '- $h').join('\n')
        : content.isNotEmpty
            ? '- ${content.split('\n').where((l) => l.trim().isNotEmpty).take(3).join('\n- ')}'
            : '- Core concepts are organized into foundational definitions, practical patterns, and common pitfalls.\n- Examples demonstrate how theory connects directly to real-world implementation.\n- Review checkpoints reinforce active recall and conceptual clarity.';

    return '''### Summary: $topic

**Main Idea**
This resource breaks down **$topic** into structured building blocks so learners can move smoothly from intuition to practical mastery.

**Key Conclusions**
$excerpt''';
  }

  String _demoKeyPoints(String topic, List<String> highlights) {
    final bullets = highlights.isNotEmpty
        ? highlights.map((h) => '- $h').join('\n')
        : '''- **Foundational Principle:** Understand why **$topic** solves the core problem before memorizing syntax or formulas.
- **Mental Model:** Break complex behavior into inputs, transformations, and outputs.
- **Edge Cases:** Pay close attention to dependencies, boundary conditions, and cleanup steps.
- **Active Recall:** Test yourself using short quizzes and flashcards right after reading.''';

    return '''### Key Points · $topic

$bullets''';
  }

  String _demoExplain(String prompt, String topic, bool integrityMode) {
    final quoteMatch = RegExp(r'"([^"]+)"').firstMatch(prompt);
    final passage = quoteMatch?.group(1);

    final focusLine = passage != null && passage.isNotEmpty
        ? 'Looking closely at the passage: *"$passage"*'
        : 'Let\'s break down **$topic** in plain, everyday language.';

    if (integrityMode) {
      return '''### Guided Explanation (Integrity Mode)

$focusLine

Think of it like building with modular blocks: each piece has one clear responsibility, and the whole system stays predictable only when you know **what changes** and **what triggers an update**.

**Guiding Questions to Think Through:**
1. What is the main input or trigger in this section?
2. What would happen if that input stayed constant versus changed?
3. How would you explain this concept to a classmate in one sentence?

Share your reasoning and I will help refine it!''';
    }

    return '''### Simple Explanation · $topic

$focusLine

**Think of an Analogy:**
Imagine a well-organized kitchen. Instead of guessing when ingredients run out, you keep a clear inventory board (state) and only restock when an order comes in (side effects or triggers).

**Step-by-Step Breakdown:**
1. **Core Concept:** Identify the primary mechanism described in $topic.
2. **How It Connects:** Every step transforms an input into a predictable result.
3. **Why It Matters:** Mastering this foundational rule prevents subtle bugs and makes advanced topics much easier.''';
  }

  String _demoOverview(String topic, List<String> highlights) {
    final snippet = highlights.isNotEmpty
        ? highlights.first
        : 'This page explores the core theory, practical workflows, and best practices around $topic.';

    return '''### Page Overview · $topic

$snippet

**3 High-Yield Study Questions to Ask:**
1. What is the single most important problem that **$topic** solves?
2. Which step or rule is easiest to misunderstand at first?
3. How can I apply this idea in a small practice exercise today?''';
  }

  String _demoQuiz(String topic, String content) {
    final lowerTopic = '$topic $content'.toLowerCase();

    if (lowerTopic.contains('neural') || lowerTopic.contains('backpropagation')) {
      return '''### Practice Quiz: $topic

1. What is the primary role of an activation function in a neural network?
a) To store training datasets on disk
b) To introduce non-linearity so the network can learn complex patterns
c) To delete hidden layers automatically
d) To convert images into text files
Answer: B

2. Which algorithm computes how much each weight contributed to prediction error?
a) Backpropagation
b) Binary search
c) QuickSort
d) Tokenization
Answer: A

3. What does a loss function measure?
a) Network RAM usage
b) How far model predictions are from actual targets
c) CPU clock speed
d) Number of hidden layers
Answer: B

4. Why is dropout commonly used during training?
a) To increase overfitting
b) To reduce overfitting by randomly deactivating neurons
c) To bypass gradient descent
d) To remove the output layer
Answer: B

5. Which hyperparameter controls the step size of weight updates?
a) Batch norm
b) Learning rate
c) Bias constant
d) Epoch label
Answer: B''';
    }

    if (lowerTopic.contains('atp') ||
        lowerTopic.contains('respiration') ||
        lowerTopic.contains('glycolysis')) {
      return '''### Practice Quiz: $topic

1. Where does glycolysis occur inside the cell?
a) Mitochondrial matrix
b) Cytoplasm
c) Nucleus
d) Ribosome
Answer: B

2. What is the primary energy currency produced by cellular respiration?
a) DNA
b) ATP
c) RNA
d) Chlorophyll
Answer: B

3. What role does oxygen play in aerobic cellular respiration?
a) It splits glucose in glycolysis
b) It acts as the final electron acceptor in the electron transport chain
c) It builds amino acids directly
d) It replaces ATP synthase
Answer: B

4. Which stage generates the largest yield of ATP?
a) Glycolysis
b) Citric Acid Cycle
c) Oxidative Phosphorylation
d) Fermentation
Answer: C

5. What do NADH and FADH2 carry to the electron transport chain?
a) High-energy electrons
b) Glucose monomers
c) Nitrogen gas
d) Calcium ions
Answer: A''';
    }

    return '''### Practice Quiz: $topic

1. What is the best way to approach complex concepts in $topic?
a) Memorize syntax without context
b) Break the system into inputs, transformations, and outputs
c) Skip foundational definitions
d) Avoid testing your understanding
Answer: B

2. Why should state or core data structures be updated predictably?
a) To make debugging and reasoning about changes reliable
b) To increase memory fragmentation
c) To hide errors from the user
d) To disable re-rendering completely
Answer: A

3. When should cleanup logic or resource release be performed?
a) Never, resources clean themselves instantly
b) When a component unmounts or a task finishes
c) Only before the application launches
d) Inside every loop iteration
Answer: B

4. Which study technique pairs best with reading technical documentation?
a) Active recall using quizzes and flashcards
b) Passive skimming without notes
c) Reading only the footer links
d) Avoiding practical examples
Answer: A

5. What happens when a dependency is omitted from an effect or reactive rule?
a) The logic automatically predicts future values
b) The system may read stale values and behave unexpectedly
c) Execution speed doubles automatically
d) No side effects can ever run
Answer: B''';
  }

  String _demoFlashcards(String topic, String content) {
    final lowerTopic = '$topic $content'.toLowerCase();

    if (lowerTopic.contains('neural') || lowerTopic.contains('backpropagation')) {
      return '''### Study Flashcards: $topic

**Front:** Activation Function
**Back:** A mathematical function (such as ReLU or sigmoid) applied to a neuron's output to introduce non-linearity.

**Front:** Backpropagation
**Back:** The algorithm that applies the chain rule from output to input to compute weight gradients during training.

**Front:** Loss Function
**Back:** A metric quantifying how far a neural network's predictions are from the true target values.

**Front:** Learning Rate
**Back:** A hyperparameter controlling the step size taken during gradient descent weight updates.

**Front:** Overfitting
**Back:** When a model memorizes training data noise rather than generalizing well to unseen examples.''';
    }

    if (lowerTopic.contains('atp') ||
        lowerTopic.contains('respiration') ||
        lowerTopic.contains('glycolysis')) {
      return '''### Study Flashcards: $topic

**Front:** ATP (Adenosine Triphosphate)
**Back:** The primary energy-carrying molecule used to power cellular processes.

**Front:** Glycolysis
**Back:** The cytoplasmic pathway that splits one glucose molecule into two pyruvate molecules, netting 2 ATP.

**Front:** Citric Acid Cycle
**Back:** Mitochondrial matrix pathway that oxidizes acetyl-CoA and generates NADH and FADH2 electron carriers.

**Front:** Oxidative Phosphorylation
**Back:** The stage using the electron transport chain and ATP synthase to produce roughly 28–32 ATP.

**Front:** Final Electron Acceptor
**Back:** Oxygen (O2), which combines with electrons and protons at the end of the electron transport chain to form water.''';
    }

    return '''### Study Flashcards: $topic

**Front:** Core Concept of $topic
**Back:** Organizing complex logic into small, predictable, and reusable building blocks.

**Front:** Immutability
**Back:** Creating updated copies of data instead of mutating existing state in place, enabling reliable change tracking.

**Front:** Dependency Tracking
**Back:** Explicitly listing inputs a calculation or side effect relies on so updates happen only when needed.

**Front:** Cleanup Function
**Back:** Logic that cancels active timers, listeners, or subscriptions before re-running or tearing down.

**Front:** Active Recall
**Back:** Testing yourself with questions and flashcards rather than passively re-reading notes.''';
  }

  String _demoChatReply(
    String prompt,
    String topic,
    String pageContent,
    List<String> highlights,
    bool integrityMode,
  ) {
    if (integrityMode) {
      return '''Great question about **$topic**! Since **Integrity Mode** is enabled, let's work through it step by step:

1. **Identify the core concept:** What specific part of "$prompt" are you trying to connect?
2. **Check the context:** ${highlights.isNotEmpty ? 'Notice this detail from your page: *"${highlights.first}"*' : 'Review the definitions and examples on the current page.'}
3. **Next step:** Try stating your initial hypothesis or first step, and I'll guide you from there!''';
    }

    final contextHint = highlights.isNotEmpty
        ? '\n\n**From your active page ($topic):**\n> ${highlights.first}'
        : '';

    return '''Here is a helpful breakdown for your question on **$topic**:

- **Direct Takeaway:** Focus on how the inputs and rules interact in "$prompt" rather than memorizing isolated details.
- **Practical Tip:** You can tap **Tools** in the bottom bar to auto-generate a **5-question Quiz**, **Flashcards**, or a **Summary** grounded in this page.$contextHint''';
  }
}

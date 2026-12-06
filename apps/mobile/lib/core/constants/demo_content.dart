class DemoPage {
  final String id;
  final String title;
  final String url;
  final String category;
  final String summary;
  final String markdownContent;

  const DemoPage({
    required this.id,
    required this.title,
    required this.url,
    required this.category,
    required this.summary,
    required this.markdownContent,
  });

  String toHtml() {
    final escapedTitle = title;
    final paragraphs = markdownContent
        .split('\n\n')
        .map((block) {
          final trimmed = block.trim();
          if (trimmed.startsWith('# ')) {
            return '<h1>${trimmed.substring(2)}</h1>';
          } else if (trimmed.startsWith('## ')) {
            return '<h2>${trimmed.substring(3)}</h2>';
          } else if (trimmed.startsWith('### ')) {
            return '<h3>${trimmed.substring(4)}</h3>';
          } else if (trimmed.startsWith('- ')) {
            final items = trimmed
                .split('\n')
                .map((l) => '<li>${l.replaceFirst(RegExp(r'^-\s*'), '')}</li>')
                .join('');
            return '<ul>$items</ul>';
          } else if (trimmed.startsWith('> ')) {
            return '<blockquote>${trimmed.substring(2)}</blockquote>';
          } else if (trimmed.startsWith('```')) {
            final code = trimmed
                .replaceAll(RegExp(r'^```\w*\n?'), '')
                .replaceAll(RegExp(r'\n?```$'), '');
            return '<pre><code>$code</code></pre>';
          }
          return '<p>$trimmed</p>';
        })
        .join('\n');

    return '''
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>$escapedTitle</title>
  <style>
    :root {
      color-scheme: dark light;
    }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
      margin: 0;
      padding: 24px 20px 64px;
      line-height: 1.65;
      background: #0f172a;
      color: #e2e8f0;
    }
    .badge {
      display: inline-block;
      background: rgba(59, 130, 246, 0.18);
      color: #60a5fa;
      border: 1px solid rgba(59, 130, 246, 0.35);
      padding: 4px 10px;
      border-radius: 999px;
      font-size: 12px;
      font-weight: 700;
      letter-spacing: 0.05em;
      text-transform: uppercase;
      margin-bottom: 12px;
    }
    h1 { font-size: 26px; line-height: 1.25; margin: 8px 0 16px; color: #f8fafc; }
    h2 { font-size: 20px; margin: 24px 0 10px; color: #93c5fd; }
    h3 { font-size: 17px; margin: 18px 0 8px; color: #bfdbfe; }
    p { margin: 0 0 14px; font-size: 16px; }
    ul { padding-left: 20px; margin: 0 0 16px; }
    li { margin-bottom: 8px; }
    blockquote {
      margin: 16px 0;
      padding: 12px 16px;
      border-left: 4px solid #3b82f6;
      background: rgba(59, 130, 246, 0.1);
      border-radius: 0 12px 12px 0;
      font-style: italic;
    }
    pre {
      background: #020617;
      border: 1px solid rgba(255,255,255,0.1);
      padding: 14px;
      border-radius: 12px;
      overflow-x: auto;
      font-size: 13px;
    }
  </style>
</head>
<body>
  <div class="badge">Offline Demo Lesson · $category</div>
  <main>
    $paragraphs
  </main>
</body>
</html>
''';
  }
}

class DemoContent {
  static const List<DemoPage> demoPages = [
    DemoPage(
      id: 'react-hooks',
      title: 'React Hooks & State Guide',
      url: 'edu://demo/react-hooks',
      category: 'Computer Science',
      summary: 'Learn how useState and useEffect manage component state and side effects.',
      markdownContent: '''# React Hooks & State Guide

Hooks let you use state and other React features inside function components without writing classes. They allow you to organize stateful logic into reusable functions.

## Managing State with useState

The useState hook declares a state variable that persists across component re-renders. Calling the setter function schedules an update and tells React to re-render the component with the new state value.

```
const [count, setCount] = useState(0);
```

- Always treat state as immutable when updating objects or arrays.
- Use functional updates like setCount(c => c + 1) when the next state depends on the previous state.
- Keep state minimal and derive computed values during render whenever possible.

## Synchronizing Effects with useEffect

The useEffect hook lets you synchronize a component with an external system, such as a network API, browser timer, or WebSocket subscription.

> Effects run after the browser paints the screen, keeping your UI responsive during updates.

- Provide an accurate dependency array so the effect re-runs only when its inputs change.
- Return a cleanup function from your effect to cancel subscriptions or timers when the component unmounts.''',
    ),
    DemoPage(
      id: 'neural-networks',
      title: 'Introduction to Neural Networks',
      url: 'edu://demo/neural-networks',
      category: 'AI & ML',
      summary: 'Understand perceptrons, activation functions, loss, and backpropagation.',
      markdownContent: '''# Introduction to Neural Networks

Artificial neural networks are computing systems inspired by biological neural networks. They learn patterns directly from data by adjusting internal weights through training.

## Layers and Activation Functions

A feedforward neural network consists of an input layer, one or more hidden layers, and an output layer. Each neuron computes a weighted sum of its inputs, adds a bias term, and applies a non-linear activation function such as ReLU or sigmoid.

- Input Layer: Receives raw features like pixel intensities or word embeddings.
- Hidden Layers: Extract hierarchical representations and abstract patterns.
- Activation Functions: Introduce non-linearity so the network can model complex curves instead of only straight lines.

## Training via Backpropagation

During training, a loss function measures how far predictions are from ground truth targets. Gradient descent uses backpropagation to compute how much each weight contributed to the error.

> Backpropagation applies the chain rule of calculus layer by layer from output back to input.

- Learning rate controls the step size of each parameter update.
- Regularization techniques like dropout help prevent overfitting on small datasets.''',
    ),
    DemoPage(
      id: 'biology-atp',
      title: 'Cellular Respiration & ATP',
      url: 'edu://demo/biology-atp',
      category: 'Biology',
      summary: 'Explore glycolysis, the citric acid cycle, and oxidative phosphorylation.',
      markdownContent: '''# Cellular Respiration & ATP

Cellular respiration is the metabolic pathway cells use to convert chemical energy from glucose into adenosine triphosphate (ATP), the universal energy currency of life.

## Three Core Stages

Aerobic respiration proceeds through three interconnected stages inside the cytoplasm and mitochondria.

- Glycolysis: Occurs in the cytoplasm, splitting one 6-carbon glucose molecule into two 3-carbon pyruvate molecules and netting 2 ATP.
- Citric Acid Cycle (Krebs Cycle): Takes place in the mitochondrial matrix, generating high-energy electron carriers NADH and FADH2 while releasing carbon dioxide.
- Oxidative Phosphorylation: Uses the electron transport chain along the inner mitochondrial membrane to drive ATP synthase, producing roughly 28 to 32 ATP.

## Why Oxygen Matters

Oxygen serves as the final electron acceptor at the end of the electron transport chain, combining with electrons and protons to form water.

> Without oxygen, the electron transport chain stalls and cells rely on anaerobic fermentation for a small yield of ATP.''',
    ),
  ];

  static DemoPage? findByUrl(String url) {
    final normalized = url.trim().toLowerCase();
    for (final page in demoPages) {
      if (page.url.toLowerCase() == normalized) {
        return page;
      }
    }
    return null;
  }
}

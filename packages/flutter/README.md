# particle_overlay 🌌

A high-performance, cross-platform particle overlay rendering engine for Flutter, powered by a compiled Rust core. It supports 12 custom animations like Rain, Snow, Falling Hearts, Bubbles, and Matrix Rain.

---

## 🚀 Features

*   **12 Built-in Presets**: Easily mount overlays including rain showers (with bottom splash ripples), floating hearts, and rising bubbles.
*   **Highly Extensible**: Configured via parameter sliders and schema validation dynamically.
*   **Clean CustomPainters**: Fully optimized rendering engine executing animation loops off the main rebuild cycle.

---

## 📦 Installation

Add the dependency to your `pubspec.yaml`:

```yaml
dependencies:
  particle_overlay: ^1.0.1
```

Or run:

```bash
flutter pub add particle_overlay
```

---

## 🛠️ Configuration

Configure your `pubspec.yaml` to include the presets asset:

```yaml
flutter:
  assets:
    - packages/particle_overlay/assets/presets.json
```

---

## 💻 Quick Start

Use `UIEffectOverlayStack` to wrap your target widget tree and run overlay effects:

```dart
import 'package:flutter/material.dart';
import 'package:particle_overlay/effect_instance.dart';
import 'package:particle_overlay/ui_effect_overlay_stack.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: UIEffectOverlayStack(
          effects: [
            EffectInstance(
              id: 'my-rain-shower',
              presetId: 'rain-shower',
              params: {
                'density': 80,
                'speed': 14.0,
                'size': 2.25,
                'color': '#aedbf0'
              },
            ),
          ],
          child: const Center(
            child: Text('Rendered Content Under the Overlay'),
          ),
        ),
      ),
    );
  }
}
```

---

## 🎨 Included Presets

*   `rain-shower` - Continuous rain with splashes.
*   `falling-hearts` - Floating hearts with swaying rotations.
*   `snow-fall` - Wobbling snowflakes.
*   `floating-bubbles` - Rising bubbles.
*   `thunderstorm` - Heavy storm with lightning.
*   `fireworks` - Explosive color bursts.
*   `starry-night` - Twinkling stars.
*   `drifting-clouds` - Soft moving clouds.
*   `matrix-rain` - Cascading digital code columns.
*   `sakura-petals` - Fluttering cherry blossoms.
*   `moonlight` - Crescent moon and beams.
*   `autumn-leaves` - Wind-swept leaves.

---

## 📄 License

MIT

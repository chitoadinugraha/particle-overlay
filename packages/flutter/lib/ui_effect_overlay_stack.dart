import 'package:flutter/material.dart';

import 'effect_instance.dart';
import 'ui_effect_overlay.dart';

class UIEffectOverlayStack extends StatelessWidget {
  const UIEffectOverlayStack({super.key, required this.overlays});

  final List<EffectInstance> overlays;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: IgnorePointer(
          child: Stack(
            fit: StackFit.expand,
            children: [
              for (final overlay in overlays) UIEffectOverlay(overlay: overlay),
            ],
          ),
        ),
      );
}

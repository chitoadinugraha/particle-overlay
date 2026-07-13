import 'package:flutter/material.dart';

import 'effect_instance.dart';
import 'runners/autumn_leaves_painter.dart';
import 'runners/drifting_clouds_painter.dart';
import 'runners/falling_hearts_painter.dart';
import 'runners/fireworks_painter.dart';
import 'runners/floating_bubbles_painter.dart';
import 'runners/matrix_rain_painter.dart';
import 'runners/moonlight_painter.dart';
import 'runners/rain_shower_painter.dart';
import 'runners/sakura_petals_painter.dart';
import 'runners/snow_fall_painter.dart';
import 'runners/starry_night_painter.dart';
import 'runners/thunderstorm_painter.dart';

class UIEffectOverlay extends StatelessWidget {
  const UIEffectOverlay({super.key, required this.overlay});

  final EffectInstance overlay;

  @override
  Widget build(BuildContext context) => switch (overlay.presetId) {
        'rain-shower' => RainShowerOverlay(params: overlay.params),
        'falling-hearts' => FallingHeartsOverlay(params: overlay.params),
        'snow-fall' => SnowFallOverlay(params: overlay.params),
        'floating-bubbles' => FloatingBubblesOverlay(params: overlay.params),
        'thunderstorm' => ThunderstormOverlay(params: overlay.params),
        'fireworks' => FireworksOverlay(params: overlay.params),
        'starry-night' => StarryNightOverlay(params: overlay.params),
        'drifting-clouds' => DriftingCloudsOverlay(params: overlay.params),
        'matrix-rain' => MatrixRainOverlay(params: overlay.params),
        'sakura-petals' => SakuraPetalsOverlay(params: overlay.params),
        'moonlight' => MoonlightOverlay(params: overlay.params),
        'autumn-leaves' => AutumnLeavesOverlay(params: overlay.params),
        _ => const SizedBox.shrink(),
      };
}

class EffectInstance {
  const EffectInstance({
    required this.id,
    required this.presetId,
    required this.params,
  });

  final String id;
  final String presetId;
  final Map<String, Object?> params;

  EffectInstance copyWith({
    String? id,
    String? presetId,
    Map<String, Object?>? params,
  }) =>
      EffectInstance(
        id: id ?? this.id,
        presetId: presetId ?? this.presetId,
        params: params ?? this.params,
      );
}

const runnableEffectPresetIds = {
  'rain-shower',
  'falling-hearts',
  'snow-fall',
  'floating-bubbles',
  'thunderstorm',
  'fireworks',
  'starry-night',
  'drifting-clouds',
  'matrix-rain',
  'sakura-petals',
  'moonlight',
  'autumn-leaves',
};

bool isRunnableEffectPreset(String presetId) => runnableEffectPresetIds.contains(presetId);

String effectInstanceNewId(String presetId) =>
    'effect-$presetId-${DateTime.now().microsecondsSinceEpoch}';

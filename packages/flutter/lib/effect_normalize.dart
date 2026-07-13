import 'effect_instance.dart';
import 'effect_preset.dart';

EffectInstance? effectNormalize(EffectInstance overlay, EffectPreset preset) {
  final params = <String, Object?>{...preset.defaultParams()};
  for (final param in preset.parameters) {
    final raw = overlay.params[param.key];
    if (raw == null) continue;
    params[param.key] = _coerceParam(param, raw);
  }
  return EffectInstance(
    id: overlay.id.isNotEmpty ? overlay.id : effectInstanceNewId(overlay.presetId),
    presetId: overlay.presetId,
    params: params,
  );
}

Object? _coerceParam(EffectParamDef param, Object? raw) => switch (param.type) {
      EffectParamType.boolean => raw is bool
          ? raw
          : raw == true || raw == 'true' || raw == 1 || raw == '1',
      EffectParamType.color => raw is String ? raw : param.defaultValue,
      EffectParamType.number => _coerceNumber(param, raw),
    };

num _coerceNumber(EffectParamDef param, Object? raw) {
  final n = switch (raw) {
    num v => v.toDouble(),
    String v => double.tryParse(v) ?? (param.defaultValue as num? ?? 0),
    _ => param.defaultValue as num? ?? 0,
  };
  final min = param.min;
  final max = param.max;
  if (min != null && n < min) return min;
  if (max != null && n > max) return max;
  return n;
}

EffectInstance effectCreate(String presetId, EffectPreset preset, {String? id}) =>
    effectNormalize(
      EffectInstance(
        id: id ?? effectInstanceNewId(presetId),
        presetId: presetId,
        params: const {},
      ),
      preset,
    )!;

List<EffectInstance> effectNormalizeList(
  List<EffectInstance> overlays,
  EffectPresetCatalog catalog,
) {
  final seen = <String>{};
  final result = <EffectInstance>[];
  for (final overlay in overlays) {
    final preset = catalog.presetById(overlay.presetId);
    if (preset == null || seen.contains(overlay.presetId)) continue;
    final normalized = effectNormalize(overlay, preset);
    if (normalized == null) continue;
    seen.add(normalized.presetId);
    result.add(normalized);
  }
  return result;
}

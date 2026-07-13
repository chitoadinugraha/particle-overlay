import 'effect_instance.dart';
import 'effect_preset.dart';

String effectsSubtitle({
  required bool enabled,
  required List<EffectInstance> overlays,
  required EffectPresetCatalog catalog,
}) {
  if (!enabled) return 'Off';
  if (overlays.isEmpty) return 'No effects';
  if (overlays.length == 1) {
    final preset = catalog.presetById(overlays.first.presetId);
    return preset?.name ?? overlays.first.presetId;
  }
  return '${overlays.length} active Effects';
}

String effectFormatNumber(num value) {
  final negative = value < 0;
  final abs = value.abs();
  final whole = abs == abs.roundToDouble();
  final text = whole ? abs.round().toString() : abs.toStringAsFixed(1);
  final parts = text.split('.');
  final grouped = _groupDigits(parts[0]);
  final body = parts.length > 1 ? '$grouped.${parts[1]}' : grouped;
  return negative ? '-$body' : body;
}

String _groupDigits(String digits) {
  if (digits.length <= 3) return digits;
  final buf = <String>[];
  for (var i = 0; i < digits.length; i++) {
    final left = digits.length - i;
    if (left > 0 && left % 3 == 0 && i > 0) buf.add('.');
    buf.add(digits[i]);
  }
  return buf.join();
}

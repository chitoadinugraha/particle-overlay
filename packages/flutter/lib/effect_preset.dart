import 'dart:convert';

import 'package:flutter/services.dart';

enum EffectParamType { boolean, color, number }

class EffectParamDef {
  const EffectParamDef({
    required this.key,
    required this.label,
    required this.type,
    this.min,
    this.max,
    this.step,
    this.defaultValue,
  });

  final String key;
  final String label;
  final EffectParamType type;
  final num? min;
  final num? max;
  final num? step;
  final Object? defaultValue;
}

class EffectPreset {
  const EffectPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.parameters,
  });

  final String id;
  final String name;
  final String description;
  final String icon;
  final List<EffectParamDef> parameters;

  Map<String, Object?> defaultParams() => {
        for (final p in parameters) p.key: p.defaultValue,
      };
}

class EffectPresetCatalog {
  EffectPresetCatalog._(this.presets);

  final List<EffectPreset> presets;

  static EffectPresetCatalog? _cached;

  static Future<EffectPresetCatalog> load() async {
    if (_cached != null) return _cached!;
    final raw = await rootBundle.loadString('assets/effects/presets.json');
    final list = jsonDecode(raw) as List<dynamic>;
    final presets = list.map((item) => _parsePreset(item as Map<String, dynamic>)).toList();
    _cached = EffectPresetCatalog._(presets);
    return _cached!;
  }

  EffectPreset? presetById(String id) {
    for (final preset in presets) {
      if (preset.id == id) return preset;
    }
    return null;
  }

  List<EffectPreset> filter(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return presets;
    return presets
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q) ||
              p.id.toLowerCase().contains(q),
        )
        .toList();
  }
}

EffectPreset _parsePreset(Map<String, dynamic> json) => EffectPreset(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String? ?? '',
      parameters: (json['parameters'] as List<dynamic>? ?? const [])
          .map((p) => _parseParam(p as Map<String, dynamic>))
          .toList(),
    );

EffectParamDef _parseParam(Map<String, dynamic> json) => EffectParamDef(
      key: json['key'] as String,
      label: json['label'] as String,
      type: switch (json['type'] as String) {
        'boolean' => EffectParamType.boolean,
        'color' => EffectParamType.color,
        _ => EffectParamType.number,
      },
      min: json['min'] as num?,
      max: json['max'] as num?,
      step: json['step'] as num?,
      defaultValue: json['default'],
    );

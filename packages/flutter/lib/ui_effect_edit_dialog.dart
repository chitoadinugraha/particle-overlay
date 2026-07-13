import 'dart:ui';
import 'package:flutter/material.dart';

import 'effect_instance.dart';
import 'effect_normalize.dart';
import 'effect_paint_util.dart';
import 'effect_preset.dart';
import 'effect_subtitle.dart';

class UIEffectEditDialog extends StatefulWidget {
  const UIEffectEditDialog({
    super.key,
    required this.catalog,
    required this.overlay,
    required this.onChanged,
    this.isNew = false,
  });

  final EffectPresetCatalog catalog;
  final EffectInstance overlay;
  final ValueChanged<EffectInstance> onChanged;
  final bool isNew;

  @override
  State<UIEffectEditDialog> createState() => _UIEffectEditDialogState();
}

class _UIEffectEditDialogState extends State<UIEffectEditDialog> {
  late final EffectPreset _preset = widget.catalog.presetById(widget.overlay.presetId)!;
  late final Map<String, Object?> _params = {
    ..._preset.defaultParams(),
    ...widget.overlay.params,
  };

  void _setParam(String key, Object? value) => setState(() {
        _params[key] = value;
        final normalized = effectNormalize(_buildDraft(), _preset);
        if (normalized != null) {
          widget.onChanged(normalized);
        }
      });

  EffectInstance _buildDraft() => EffectInstance(
        id: widget.overlay.id,
        presetId: widget.overlay.presetId,
        params: _params,
      );

  void _save() {
    final normalized = effectNormalize(_buildDraft(), _preset);
    if (normalized == null) return;
    Navigator.of(context).pop(normalized);
  }

  void _remove() => Navigator.of(context).pop(const _EffectEditRemoved());

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      alignment: Alignment.bottomRight,
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.only(right: 20, bottom: 84, left: 20, top: 40),
      child: SizedBox(
        width: 320,
        height: 480,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Material(
              color: isDark ? const Color(0xF218181B) : const Color(0xFAFFFFFF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.08),
                ),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _preset.name,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? const Color(0xFFE4E4E7) : const Color(0xFF27272A),
                                ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Close',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close, size: 18),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      children: [
                        for (final param in _preset.parameters) _buildField(param),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FilledButton(
                          onPressed: _save,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(36),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Save'),
                        ),
                        if (!widget.isNew) ...[
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: _remove,
                            style: TextButton.styleFrom(
                              foregroundColor: colorScheme.error,
                              minimumSize: const Size.fromHeight(32),
                            ),
                            child: const Text('Hapus Efek'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(EffectParamDef param) {
    final value = _params[param.key] ?? param.defaultValue;
    return switch (param.type) {
      EffectParamType.boolean => SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(param.label),
          value: value == true,
          onChanged: (v) => _setParam(param.key, v),
        ),
      EffectParamType.color => ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(param.label),
          subtitle: Text(value?.toString() ?? ''),
          trailing: _ColorSwatch(
            color: effectParseColor((value as String?) ?? '#ffffff'),
            onPick: (c) => _setParam(param.key, effectColorToHex(c)),
          ),
        ),
      EffectParamType.number => _NumberParamField(
          param: param,
          value: (value as num?) ?? (param.defaultValue as num? ?? 0),
          onChanged: (v) => _setParam(param.key, v),
        ),
    };
  }
}

class _NumberParamField extends StatelessWidget {
  const _NumberParamField({
    required this.param,
    required this.value,
    required this.onChanged,
  });

  final EffectParamDef param;
  final num value;
  final ValueChanged<num> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(param.label)),
                Text(
                  effectFormatNumber(value),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ],
            ),
            Slider(
              value: value.toDouble().clamp(
                (param.min ?? value).toDouble(),
                (param.max ?? value).toDouble(),
              ),
              min: (param.min ?? 0).toDouble(),
              max: (param.max ?? 100).toDouble(),
              divisions: param.step == null
                  ? null
                  : (((param.max ?? 100) - (param.min ?? 0)) / param.step!).round().clamp(1, 500),
              onChanged: (v) {
                final step = param.step?.toDouble();
                final next = step == null ? v : (v / step).round() * step;
                onChanged(next);
              },
            ),
          ],
        ),
      );
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({required this.color, required this.onPick});

  final Color color;
  final ValueChanged<Color> onPick;

  static const _swatches = [
    Color(0xFFFF6B81),
    Color(0xFFAEDBF0),
    Color(0xFFFFFFFF),
    Color(0xFF8AE2FF),
    Color(0xFFFFB347),
    Color(0xFFB388FF),
    Color(0xFF7FAEC6),
    Color(0xFF2ECC71),
  ];

  @override
  Widget build(BuildContext context) => PopupMenuButton<Color>(
        tooltip: 'Pick color',
        itemBuilder: (context) => [
          for (final swatch in _swatches)
            PopupMenuItem(
              value: swatch,
              child: Row(
                children: [
                  CircleAvatar(radius: 10, backgroundColor: swatch),
                  const SizedBox(width: 10),
                  Text(effectColorToHex(swatch).toUpperCase()),
                ],
              ),
            ),
        ],
        onSelected: onPick,
        child: CircleAvatar(radius: 14, backgroundColor: color),
      );
}

class _EffectEditRemoved {
  const _EffectEditRemoved();
}

bool effectEditWasRemoved(Object? result) => result is _EffectEditRemoved;

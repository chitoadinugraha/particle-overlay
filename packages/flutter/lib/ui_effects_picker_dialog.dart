import 'dart:ui';
import 'package:flutter/material.dart';

import 'effect_instance.dart';
import 'effect_normalize.dart';
import 'effect_preset.dart';
import 'ui_effect_edit_dialog.dart';

Future<List<EffectInstance>?> uiEffectsPickerOpen(BuildContext context, {required List<EffectInstance> initial}) async {
  final catalog = await EffectPresetCatalog.load();
  if (!context.mounted) return null;
  return showDialog<List<EffectInstance>>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    builder: (context) => UIEffectsPickerDialog(
      catalog: catalog,
      overlays: initial,
      onChanged: (_) {},
    ),
  ).then((result) => result == null ? null : effectNormalizeList(result, catalog));
}

class UIEffectsPickerDialog extends StatefulWidget {
  const UIEffectsPickerDialog({
    super.key,
    required this.catalog,
    required this.overlays,
    required this.onChanged,
  });

  final EffectPresetCatalog catalog;
  final List<EffectInstance> overlays;
  final ValueChanged<List<EffectInstance>> onChanged;

  @override
  State<UIEffectsPickerDialog> createState() => _UIEffectsPickerDialogState();
}

class _UIEffectsPickerDialogState extends State<UIEffectsPickerDialog> {
  final _search = TextEditingController();
  var _query = '';
  late final List<EffectInstance> _overlays = List<EffectInstance>.from(widget.overlays);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  EffectInstance? _overlayForPreset(String presetId) {
    for (final overlay in _overlays) {
      if (overlay.presetId == presetId) return overlay;
    }
    return null;
  }

  List<EffectPreset> get _sortedPresets {
    final presets = widget.catalog.filter(_query);
    return [...presets]..sort((a, b) {
        final aOn = _overlayForPreset(a.id) != null;
        final bOn = _overlayForPreset(b.id) != null;
        if (aOn == bOn) return 0;
        return aOn ? -1 : 1;
      });
  }

  void _upsertOverlay(EffectInstance overlay) => setState(() {
        final index = _overlays.indexWhere((o) => o.presetId == overlay.presetId);
        if (index >= 0) {
          _overlays[index] = overlay;
        } else {
          _overlays.add(overlay);
        }
        widget.onChanged(_overlays);
      });

  void _removeOverlay(String presetId) => setState(() {
        _overlays.removeWhere((o) => o.presetId == presetId);
        widget.onChanged(_overlays);
      });

  void _togglePreset(EffectPreset preset, bool enabled) {
    if (!isRunnableEffectPreset(preset.id)) return;
    if (enabled) {
      if (_overlayForPreset(preset.id) != null) return;
      _upsertOverlay(effectCreate(preset.id, preset));
      return;
    }
    _removeOverlay(preset.id);
  }

  Future<void> _configurePreset(EffectPreset preset) async {
    if (!isRunnableEffectPreset(preset.id)) return;
    final existing = _overlayForPreset(preset.id);
    if (existing == null) return;
    if (!mounted) return;
    final result = await showDialog<Object?>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: true,
      builder: (context) => UIEffectEditDialog(
        catalog: widget.catalog,
        overlay: existing,
        onChanged: (updated) {
          _upsertOverlay(updated);
        },
      ),
    );
    if (!mounted || result == null) return;
    if (effectEditWasRemoved(result)) {
      _removeOverlay(preset.id);
      return;
    }
    if (result is EffectInstance) _upsertOverlay(result);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final presets = _sortedPresets;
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
                            'Atmosfer & Efek',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? const Color(0xFFE4E4E7) : const Color(0xFF27272A),
                                ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Close',
                          onPressed: () => Navigator.of(context).pop(_overlays),
                          icon: const Icon(Icons.close, size: 18),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: TextField(
                      controller: _search,
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Cari efek...',
                        prefixIcon: const Icon(Icons.search, size: 18),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                  Expanded(
                    child: presets.isEmpty
                        ? Center(
                            child: Text(
                              'Tidak ada efek ditemukan',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                            itemCount: presets.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 4),
                            itemBuilder: (context, index) {
                              final preset = presets[index];
                              final active = _overlayForPreset(preset.id) != null;
                              final runnable = isRunnableEffectPreset(preset.id);
                              return ListTile(
                                enabled: runnable,
                                dense: true,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                leading: _EffectPresetIcon(icon: preset.icon),
                                title: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        preset.name,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: isDark ? const Color(0xFFF4F4F5) : const Color(0xFF18181B),
                                        ),
                                      ),
                                    ),
                                    if (!runnable)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                        decoration: BoxDecoration(
                                          color: colorScheme.surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          'Soon',
                                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                                color: colorScheme.onSurfaceVariant,
                                                fontSize: 10,
                                              ),
                                        ),
                                      ),
                                  ],
                                ),
                                subtitle: Text(
                                  preset.description,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A),
                                  ),
                                ),
                                trailing: runnable
                                    ? Transform.scale(
                                        scale: 0.8,
                                        child: Switch.adaptive(
                                          value: active,
                                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          onChanged: (enabled) => _togglePreset(preset, enabled),
                                        ),
                                      )
                                    : null,
                                onTap: active && runnable ? () => _configurePreset(preset) : null,
                              );
                            },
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
}

class _EffectPresetIcon extends StatelessWidget {
  const _EffectPresetIcon({required this.icon});

  final String icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: 18,
      backgroundColor: colorScheme.surfaceContainerHighest,
      child: Icon(_mapIcon(icon), size: 18, color: colorScheme.onSurfaceVariant),
    );
  }

  IconData _mapIcon(String iconify) {
    if (iconify.contains('heart')) return Icons.favorite;
    if (iconify.contains('weather-pouring') || iconify.contains('rain')) return Icons.grain;
    if (iconify.contains('snowflake')) return Icons.ac_unit;
    if (iconify.contains('bubble') || iconify.contains('circle-multiple')) return Icons.bubble_chart_outlined;
    if (iconify.contains('lightning')) return Icons.thunderstorm;
    if (iconify.contains('firework')) return Icons.celebration_outlined;
    if (iconify.contains('night') || iconify.contains('star')) return Icons.nightlight_round;
    if (iconify.contains('cloud')) return Icons.cloud_outlined;
    if (iconify.contains('matrix')) return Icons.terminal;
    if (iconify.contains('sakura') || iconify.contains('flower')) return Icons.local_florist_outlined;
    if (iconify.contains('moon')) return Icons.brightness_3_outlined;
    if (iconify.contains('leaf')) return Icons.eco_outlined;
    return Icons.auto_awesome_outlined;
  }
}

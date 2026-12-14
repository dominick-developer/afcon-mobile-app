import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../data/explore_models.dart';

class DestinationFilterResult {
  final List<String> type;
  final List<String> region;
  final List<String> experience;
  final bool? familyFriendly;
  final bool? verifiedOnly;

  DestinationFilterResult({
    this.type = const [],
    this.region = const [],
    this.experience = const [],
    this.familyFriendly,
    this.verifiedOnly,
  });
}

class FilterBottomSheet extends StatefulWidget {
  final List<ExploreFilterDefinition> filters;
  final DestinationFilterResult initial;
  const FilterBottomSheet({
    super.key,
    required this.filters,
    required this.initial,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  final Set<String> _type = {};
  final Set<String> _region = {};
  final Set<String> _experience = {};
  bool? _familyFriendly;
  bool? _verifiedOnly;

  @override
  void initState() {
    super.initState();
    _type.addAll(widget.initial.type);
    _region.addAll(widget.initial.region);
    _experience.addAll(widget.initial.experience);
    _familyFriendly = widget.initial.familyFriendly;
    _verifiedOnly = widget.initial.verifiedOnly;
  }

  ExploreFilterDefinition? _find(String key) {
    for (final f in widget.filters) {
      if (f.key == key) return f;
    }
    return null;
  }

  void _apply() {
    Navigator.pop(
      context,
      DestinationFilterResult(
        type: _type.toList(),
        region: _region.toList(),
        experience: _experience.toList(),
        familyFriendly: _familyFriendly,
        verifiedOnly: _verifiedOnly,
      ),
    );
  }

  void _reset() {
    setState(() {
      _type.clear();
      _region.clear();
      _experience.clear();
      _familyFriendly = null;
      _verifiedOnly = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 10),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    const Text('Filters',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w900)),
                    const Spacer(),
                    TextButton(
                      onPressed: _reset,
                      child: const Text('Reset All',
                          style: TextStyle(color: AppColors.error)),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.border),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    _multiSection('type', 'Destination Type', _type),
                    _multiSection('region', 'Region', _region),
                    _multiSection('experience', 'Experience', _experience),
                    _toggleSection(
                      'family_friendly',
                      'Family Friendly',
                      _familyFriendly,
                      (v) => setState(() => _familyFriendly = v),
                    ),
                    _toggleSection(
                      'verified_only',
                      'Verified Information Only',
                      _verifiedOnly,
                      (v) => setState(() => _verifiedOnly = v),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.border),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _apply,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.navy,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Apply Filters',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w900)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _multiSection(String key, String label, Set<String> selected) {
    final def = _find(key);
    if (def == null || def.options.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: def.options.map((opt) {
              final active = selected.contains(opt.value);
              return InkWell(
                onTap: () {
                  setState(() {
                    if (active) {
                      selected.remove(opt.value);
                    } else {
                      selected.add(opt.value);
                    }
                  });
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: active ? AppColors.navy : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: active ? AppColors.navy : AppColors.border,
                    ),
                  ),
                  child: Text(
                    opt.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: active ? Colors.white : AppColors.ink,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _toggleSection(
    String key,
    String label,
    bool? value,
    ValueChanged<bool?> onChanged,
  ) {
    final def = _find(key);
    if (def == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w900)),
        value: value ?? false,
        activeColor: AppColors.navy,
        onChanged: onChanged,
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/business_wizard_models.dart';
import '../../data/provider_wizard_models.dart';
import '../../data/provider_wizard_repository.dart';

class Step3LocationCoverage extends StatefulWidget {
  final ProviderWizardState state;
  final ValueChanged<ProviderWizardState> onStateChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step3LocationCoverage({
    super.key,
    required this.state,
    required this.onStateChanged,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step3LocationCoverage> createState() =>
      _Step3LocationCoverageState();
}

class _Step3LocationCoverageState extends State<Step3LocationCoverage> {
  final _formKey = GlobalKey<FormState>();
  final _addressCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  final _coverageCtrl = TextEditingController();
  final _repo = ProviderWizardRepository();

  List<dynamic> _countries = [];
  List<dynamic> _regions = [];
  List<dynamic> _cities = [];
  String? _countryIso;
  String? _countryId;
  String? _regionId;
  String? _cityId;
  final List<String> _coverageAreas = [];

  bool _loadingCountries = true;
  bool _loadingRegions = false;
  bool _loadingCities = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.state.location != null) {
      _countryId = widget.state.location!.countryId;
      _cityId = widget.state.location!.cityId;
      _addressCtrl.text = widget.state.location!.address;
      _latCtrl.text = widget.state.location!.latitude?.toString() ?? '';
      _lngCtrl.text = widget.state.location!.longitude?.toString() ?? '';
    }
    _coverageAreas.addAll(widget.state.coverageAreas);
    _loadCountries();
  }

  Future<void> _loadCountries() async {
    try {
      final list = await _repo.listCountries();
      if (!mounted) return;
      setState(() {
        _countries = list;
        _loadingCountries = false;
        if (_countryId != null) {
          final match = list
              .whereType<Map<String, dynamic>>()
              .firstWhere(
                (c) => c['id'] == _countryId,
                orElse: () => <String, dynamic>{},
              );
          if (match.isNotEmpty) {
            _countryIso = match['isoCode'] as String?;
            _loadRegions(_countryIso!);
          }
        }
      });
    } catch (_) {
      if (mounted) setState(() => _loadingCountries = false);
    }
  }

  Future<void> _loadRegions(String iso) async {
    setState(() {
      _loadingRegions = true;
      _regions = [];
      _regionId = null;
      _cities = [];
      _cityId = null;
    });
    try {
      final list = await _repo.listRegions(iso);
      if (!mounted) return;
      setState(() {
        _regions = list;
        _loadingRegions = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingRegions = false);
    }
  }

  Future<void> _loadCities(String regionId) async {
    setState(() {
      _loadingCities = true;
      _cities = [];
      _cityId = null;
    });
    try {
      final list = await _repo.listCities(regionId);
      if (!mounted) return;
      setState(() {
        _cities = list;
        _loadingCities = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingCities = false);
    }
  }

  void _addCoverageArea() {
    final text = _coverageCtrl.text.trim();
    if (text.isEmpty) return;
    if (_coverageAreas.contains(text)) {
      _coverageCtrl.clear();
      return;
    }
    setState(() {
      _coverageAreas.add(text);
      _coverageCtrl.clear();
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.state.businessId == null) {
      setState(() => _error = 'Complete step 2 first.');
      return;
    }
    if (_countryId == null) {
      setState(() => _error = 'Please select a country.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final location = BusinessLocationData(
        countryId: _countryId!,
        cityId: _cityId,
        address: _addressCtrl.text.trim(),
        latitude: double.tryParse(_latCtrl.text.trim()),
        longitude: double.tryParse(_lngCtrl.text.trim()),
      );
      await _repo.saveStep3(
        businessId: widget.state.businessId!,
        location: location,
        coverageAreas: _coverageAreas,
      );
      widget.onStateChanged(widget.state.copyWith(
        location: location,
        coverageAreas: List.from(_coverageAreas),
      ));
      widget.onNext();
    } catch (e) {
      setState(() =>
          _error = e.toString().replaceFirst('ApiException: ', ''));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _coverageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Location & Coverage',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Where do you operate from, and which areas do you cover?',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),

          _label('Country'),
          _loadingCountries
              ? _loadingBox()
              : _countryDropdown(),
          const SizedBox(height: 14),
          _label('Region'),
          _loadingRegions ? _loadingBox() : _regionDropdown(),
          const SizedBox(height: 14),
          _label('City / District'),
          _loadingCities ? _loadingBox() : _cityDropdown(),
          const SizedBox(height: 14),
          _label('Street Address'),
          TextFormField(
            controller: _addressCtrl,
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Required' : null,
            decoration: _inputDec(
              hint: 'e.g. Nyerere Road, Plot 5',
              icon: Icons.location_on_outlined,
            ),
          ),
          const SizedBox(height: 14),
          _label('Coordinates (optional)'),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _latCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _inputDec(
                    hint: 'Latitude',
                    icon: Icons.my_location,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _lngCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _inputDec(
                    hint: 'Longitude',
                    icon: Icons.place_outlined,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          _label('Service Coverage Areas'),
          const Text(
            'Add regions, cities or zones where you provide services.',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _coverageCtrl,
                  onSubmitted: (_) => _addCoverageArea(),
                  decoration: _inputDec(
                    hint: 'e.g. Arusha, Moshi, Dar es Salaam',
                    icon: Icons.map_outlined,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _addCoverageArea,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.violet,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(48, 48),
                ),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          if (_coverageAreas.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _coverageAreas.map((a) {
                return Chip(
                  label: Text(a),
                  backgroundColor:
                      AppColors.violet.withValues(alpha: 0.12),
                  labelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.violet,
                  ),
                  deleteIconColor: AppColors.violet,
                  onDeleted: () {
                    setState(() => _coverageAreas.remove(a));
                  },
                );
              }).toList(),
            ),
          ],

          if (_error != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _error!,
                style: const TextStyle(
                    color: AppColors.error, fontSize: 12),
              ),
            ),
          ],

          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving ? null : widget.onBack,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: const StadiumBorder(),
                    side: const BorderSide(color: AppColors.border),
                    foregroundColor: AppColors.ink,
                  ),
                  child: const Text('Back'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.violet,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                    shape: const StadiumBorder(),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text(
                          'Save & Continue',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w900),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          t,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: AppColors.textSecondary,
          ),
        ),
      );

  Widget _loadingBox() => Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: const Center(
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );

  Widget _countryDropdown() {
    if (_countries.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text('No countries available.',
            style: TextStyle(fontSize: 12)),
      );
    }
    return DropdownButtonFormField<String>(
      value: _countryIso,
      isExpanded: true,
      decoration: _inputDec(hint: 'Select country', icon: Icons.public),
      items: _countries.map<DropdownMenuItem<String>>((c) {
        final m = c as Map<String, dynamic>;
        return DropdownMenuItem(
          value: m['isoCode'] as String,
          child: Text('${m['name']} (${m['isoCode']})'),
        );
      }).toList(),
      onChanged: (iso) {
        if (iso == null) return;
        final match = _countries
            .whereType<Map<String, dynamic>>()
            .firstWhere((c) => c['isoCode'] == iso);
        setState(() {
          _countryIso = iso;
          _countryId = match['id'] as String;
        });
        _loadRegions(iso);
      },
    );
  }

  Widget _regionDropdown() {
    if (_regions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          'No regions available for this country yet.',
          style: TextStyle(fontSize: 12),
        ),
      );
    }
    return DropdownButtonFormField<String>(
      value: _regionId,
      isExpanded: true,
      decoration: _inputDec(hint: 'Select region', icon: Icons.map_outlined),
      items: _regions.map<DropdownMenuItem<String>>((r) {
        final m = r as Map<String, dynamic>;
        return DropdownMenuItem(
          value: m['id'] as String,
          child: Text(m['name'] as String),
        );
      }).toList(),
      onChanged: (id) {
        if (id == null) return;
        setState(() => _regionId = id);
        _loadCities(id);
      },
    );
  }

  Widget _cityDropdown() {
    if (_cities.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          'No cities available. You can still proceed.',
          style: TextStyle(fontSize: 12),
        ),
      );
    }
    return DropdownButtonFormField<String>(
      value: _cityId,
      isExpanded: true,
      decoration:
          _inputDec(hint: 'Select city', icon: Icons.location_city),
      items: _cities.map<DropdownMenuItem<String>>((c) {
        final m = c as Map<String, dynamic>;
        return DropdownMenuItem(
          value: m['id'] as String,
          child: Text(m['name'] as String),
        );
      }).toList(),
      onChanged: (id) => setState(() => _cityId = id),
    );
  }

  InputDecoration _inputDec({required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.ink, size: 20),
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border, width: 1.4),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.violet, width: 1.6),
      ),
    );
  }
}
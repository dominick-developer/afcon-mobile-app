import '../../../../core/utils/location_helper.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/business_wizard_models.dart';
import '../../data/business_wizard_repository.dart';
import '../../../../core/utils/location_helper.dart';
class Step3Location extends StatefulWidget {
  final BusinessWizardState state;
  final ValueChanged<BusinessWizardState> onStateChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step3Location({
    super.key,
    required this.state,
    required this.onStateChanged,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step3Location> createState() => _Step3LocationState();
}

class _Step3LocationState extends State<Step3Location> {
  final _formKey = GlobalKey<FormState>();
  final _addressCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  final _repo = BusinessWizardRepository();

  List<dynamic> _countries = [];
  List<dynamic> _regions = [];
  List<dynamic> _cities = [];

  String? _selectedCountryIso;
  String? _selectedCountryId;
  String? _selectedRegionId;
  String? _selectedCityId;

  bool _loadingCountries = true;
  bool _loadingRegions = false;
  bool _loadingCities = false;
  bool _saving = false;
  bool _detecting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.state.location != null) {
      _selectedCountryId = widget.state.location!.countryId;
      _selectedCityId = widget.state.location!.cityId;
      _addressCtrl.text = widget.state.location!.address;
      _latCtrl.text = widget.state.location!.latitude?.toString() ?? '';
      _lngCtrl.text = widget.state.location!.longitude?.toString() ?? '';
    }
    _loadCountries();
  }

  Future<void> _loadCountries() async {
    try {
      final list = await _repo.listCountries();
      if (!mounted) return;
      setState(() {
        _countries = list;
        _loadingCountries = false;
        // If state has country, find its iso to load regions
        if (_selectedCountryId != null) {
          final match = _countries.whereType<Map<String, dynamic>>().firstWhere(
                (c) => c['id'] == _selectedCountryId,
                orElse: () => <String, dynamic>{},
              );
          if (match.isNotEmpty) {
            _selectedCountryIso = match['isoCode'] as String?;
            _loadRegions(_selectedCountryIso!);
          }
        }
      });
    } catch (_) {
      if (mounted) setState(() => _loadingCountries = false);
    }
  }

  Future<void> _loadRegions(String isoCode) async {
    setState(() {
      _loadingRegions = true;
      _regions = [];
      _selectedRegionId = null;
      _cities = [];
      _selectedCityId = null;
    });
    try {
      final list = await _repo.listRegions(isoCode);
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
      _selectedCityId = null;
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
Future<void> _detectLocation() async {
  setState(() {
    _detecting = true;
    _error = null;
  });
  try {
    final result = await LocationHelper.getCurrentLocation();
    setState(() {
      _latCtrl.text = result.latitude.toStringAsFixed(6);
      _lngCtrl.text = result.longitude.toStringAsFixed(6);
      _detecting = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location detected successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  } catch (e) {
    setState(() {
      _error = e.toString().replaceFirst('LocationException: ', '');
      _detecting = false;
    });
  }
}
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.state.businessId == null) {
      setState(() => _error = 'Complete step 2 first.');
      return;
    }
    if (_selectedCountryId == null) {
      setState(() => _error = 'Please select a country.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final location = BusinessLocationData(
        countryId: _selectedCountryId!,
        cityId: _selectedCityId,
        address: _addressCtrl.text.trim(),
        latitude: double.tryParse(_latCtrl.text.trim()),
        longitude: double.tryParse(_lngCtrl.text.trim()),
      );
      await _repo.saveStep3(
        businessId: widget.state.businessId!,
        location: location,
      );
      widget.onStateChanged(widget.state.copyWith(location: location));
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
            'Business Location',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Where does your business operate from?',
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
          _loadingRegions
              ? _loadingBox()
              : _regionDropdown(),

          const SizedBox(height: 14),
          _label('City / District'),
          _loadingCities
              ? _loadingBox()
              : _cityDropdown(),

          const SizedBox(height: 14),
          _label('Street Address'),
          TextFormField(
            controller: _addressCtrl,
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Required' : null,
            decoration: _inputDec(
              hint: 'e.g. Uhuru Street, Plot 12',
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
const SizedBox(height: 10),
SizedBox(
  width: double.infinity,
  child: OutlinedButton.icon(
    onPressed: _detecting ? null : _detectLocation,
    icon: _detecting
        ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.gps_fixed),
    label: Text(_detecting ? 'Detecting...' : 'Use My Current Location'),
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.green,
      side: const BorderSide(color: AppColors.green),
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: const StadiumBorder(),
    ),
  ),
),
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
                    backgroundColor: AppColors.green,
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

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: AppColors.textSecondary,
          ),
        ),
      );

  Widget _loadingBox() => Container(
        height: 52,
        margin: const EdgeInsets.only(bottom: 4),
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
        child: const Text(
          'No countries available. Please run the seed script.',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      );
    }
    return DropdownButtonFormField<String>(
      value: _selectedCountryIso,
      isExpanded: true,
      decoration: _inputDec(
        hint: 'Select country',
        icon: Icons.public,
      ),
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
          _selectedCountryIso = iso;
          _selectedCountryId = match['id'] as String;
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
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      );
    }
    return DropdownButtonFormField<String>(
      value: _selectedRegionId,
      isExpanded: true,
      decoration: _inputDec(
        hint: 'Select region',
        icon: Icons.map_outlined,
      ),
      items: _regions.map<DropdownMenuItem<String>>((r) {
        final m = r as Map<String, dynamic>;
        return DropdownMenuItem(
          value: m['id'] as String,
          child: Text(m['name'] as String),
        );
      }).toList(),
      onChanged: (id) {
        if (id == null) return;
        setState(() => _selectedRegionId = id);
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
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      );
    }
    return DropdownButtonFormField<String>(
      value: _selectedCityId,
      isExpanded: true,
      decoration: _inputDec(
        hint: 'Select city',
        icon: Icons.location_city,
      ),
      items: _cities.map<DropdownMenuItem<String>>((c) {
        final m = c as Map<String, dynamic>;
        return DropdownMenuItem(
          value: m['id'] as String,
          child: Text(m['name'] as String),
        );
      }).toList(),
      onChanged: (id) => setState(() => _selectedCityId = id),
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
        borderSide: const BorderSide(color: AppColors.green, width: 1.6),
      ),
    );
  }
}
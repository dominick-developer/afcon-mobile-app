import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/business_wizard_models.dart';
import '../../data/provider_wizard_models.dart';
import '../../data/provider_wizard_repository.dart';

class Step4ServiceDetails extends StatefulWidget {
  final ProviderWizardState state;
  final ValueChanged<ProviderWizardState> onStateChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step4ServiceDetails({
    super.key,
    required this.state,
    required this.onStateChanged,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step4ServiceDetails> createState() => _Step4ServiceDetailsState();
}

class _Step4ServiceDetailsState extends State<Step4ServiceDetails> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  final _repo = ProviderWizardRepository();

  // Dynamic fields
  final Map<String, TextEditingController> _textFields = {};
  final Map<String, Set<String>> _multiSelect = {};
  final Map<String, bool> _booleans = {};

  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _phoneCtrl.text = widget.state.contact?.phone ?? '';
    _emailCtrl.text = widget.state.contact?.email ?? '';
    _websiteCtrl.text = widget.state.contact?.website ?? '';
    _seedDynamicState();
  }

  void _seedDynamicState() {
    for (final key in _fieldKeysFor(widget.state.providerType)) {
      _textFields[key] = TextEditingController(
        text: (widget.state.providerDetails[key] as String?) ?? '',
      );
    }
    for (final key in _multiKeysFor(widget.state.providerType)) {
      final existing = widget.state.providerDetails[key];
      _multiSelect[key] = {
        if (existing is List) ...existing.map((e) => e.toString())
      };
    }
    for (final key in _boolKeysFor(widget.state.providerType)) {
      _booleans[key] =
          widget.state.providerDetails[key] as bool? ?? false;
    }
  }

  // Which text fields to show based on type
  List<String> _fieldKeysFor(ProviderType? t) {
    switch (t) {
      case ProviderType.accommodation:
        return ['roomTypes', 'amenities', 'checkInTime', 'checkOutTime'];
      case ProviderType.tourism:
        return ['packageTypes', 'destinations', 'tourDuration'];
      case ProviderType.tourGuide:
        return ['specialties', 'qualifications', 'experienceYears'];
      case ProviderType.transport:
        return ['vehicleTypes', 'passengerCapacity', 'routes'];
      case ProviderType.carRental:
        return ['vehicleModels', 'rentalConditions', 'pickupLocations'];
      case ProviderType.travelAgency:
        return ['services', 'destinationsServed'];
      case ProviderType.eventOrganizer:
        return ['eventTypes', 'capacity', 'portfolioHighlights'];
      case ProviderType.other:
        return ['servicesOffered'];
      case null:
        return [];
    }
  }

  List<String> _multiKeysFor(ProviderType? t) {
    switch (t) {
      case ProviderType.accommodation:
        return ['roomTypes'];
      case ProviderType.tourism:
        return ['packageTypes'];
      case ProviderType.tourGuide:
        return ['languages'];
      case ProviderType.transport:
        return ['vehicleTypes'];
      case ProviderType.carRental:
        return ['vehicleTypes'];
      case ProviderType.travelAgency:
        return ['services'];
      case ProviderType.eventOrganizer:
        return ['eventTypes'];
      case ProviderType.other:
      case null:
        return [];
    }
  }

  List<String> _boolKeysFor(ProviderType? t) {
    switch (t) {
      case ProviderType.accommodation:
        return ['hasParking', 'hasWifi', 'hasBreakfast'];
      case ProviderType.transport:
        return ['airConditioned', 'wheelchairAccessible'];
      case ProviderType.tourism:
        return ['customPackages', 'groupDiscounts'];
      case ProviderType.carRental:
        return ['driverAvailable', 'unlimitedMileage'];
      case ProviderType.tourGuide:
        return ['licensed'];
      case ProviderType.travelAgency:
        return ['corporateAccounts'];
      case ProviderType.eventOrganizer:
        return ['providesCatering', 'providesAudio'];
      case ProviderType.other:
      case null:
        return [];
    }
  }

  String _fieldLabel(String key) {
    switch (key) {
      case 'roomTypes':
        return 'Room Types';
      case 'amenities':
        return 'Amenities';
      case 'checkInTime':
        return 'Check-in Time';
      case 'checkOutTime':
        return 'Check-out Time';
      case 'packageTypes':
        return 'Package Types';
      case 'destinations':
        return 'Destinations Served';
      case 'tourDuration':
        return 'Typical Tour Duration';
      case 'specialties':
        return 'Specialties';
      case 'qualifications':
        return 'Qualifications';
      case 'experienceYears':
        return 'Years of Experience';
      case 'vehicleTypes':
        return 'Vehicle Types';
      case 'passengerCapacity':
        return 'Passenger Capacity';
      case 'routes':
        return 'Routes / Transfer Corridors';
      case 'vehicleModels':
        return 'Vehicle Models';
      case 'rentalConditions':
        return 'Rental Conditions';
      case 'pickupLocations':
        return 'Pickup Locations';
      case 'services':
        return 'Services Offered';
      case 'destinationsServed':
        return 'Destinations Served';
      case 'eventTypes':
        return 'Event Types';
      case 'capacity':
        return 'Event Capacity';
      case 'portfolioHighlights':
        return 'Portfolio Highlights';
      case 'servicesOffered':
        return 'Services Offered';
      case 'languages':
        return 'Languages Spoken';
      default:
        return key;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.state.businessId == null) {
      setState(() => _error = 'Complete step 2 first.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final details = <String, dynamic>{};
      _textFields.forEach((k, c) {
        if (c.text.trim().isNotEmpty) {
          details[k] = c.text.trim();
        }
      });
      _multiSelect.forEach((k, v) {
        if (v.isNotEmpty) details[k] = v.toList();
      });
      _booleans.forEach((k, v) {
        details[k] = v;
      });

      final contact = BusinessContactData(
        phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
        website:
            _websiteCtrl.text.trim().isEmpty ? null : _websiteCtrl.text.trim(),
      );

      await _repo.saveStep4(
        businessId: widget.state.businessId!,
        providerDetails: details,
        contact: contact,
        hours: const [],
      );

      widget.onStateChanged(widget.state.copyWith(
        providerDetails: details,
        contact: contact,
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
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _websiteCtrl.dispose();
    for (final c in _textFields.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final type = widget.state.providerType;
    final textKeys = _fieldKeysFor(type);
    final multiKeys = _multiKeysFor(type);
    final boolKeys = _boolKeysFor(type);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            type?.label ?? 'Service Details',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Provide details specific to your service category.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),

          ...textKeys.map((k) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: _textFields[k],
                  maxLines: k == 'amenities' || k == 'qualifications' ? 3 : 1,
                  decoration: _inputDec(hint: _fieldLabel(k), icon: _iconFor(k)),
                ),
              )),

          ...multiKeys.map((k) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _multiInput(
                  key: k,
                  label: _fieldLabel(k),
                  hint: 'Type and press Enter to add',
                ),
              )),

          if (boolKeys.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'Features',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: boolKeys.map((k) {
                  return CheckboxListTile(
                    title: Text(
                      _fieldLabel(k),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    value: _booleans[k] ?? false,
                    activeColor: AppColors.violet,
                    onChanged: (v) =>
                        setState(() => _booleans[k] = v ?? false),
                  );
                }).toList(),
              ),
            ),
          ],

          const SizedBox(height: 24),
          const Text(
            'Contact',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: _inputDec(
              hint: 'Service phone',
              icon: Icons.phone_outlined,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return null;
              if (!v.contains('@')) return 'Invalid email';
              return null;
            },
            decoration: _inputDec(
              hint: 'Service email',
              icon: Icons.email_outlined,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _websiteCtrl,
            keyboardType: TextInputType.url,
            decoration: _inputDec(
              hint: 'Website (optional)',
              icon: Icons.language,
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

  Widget _multiInput({
    required String key,
    required String label,
    required String hint,
  }) {
    final items = _multiSelect[key] ?? {};
    final ctrl = TextEditingController();
    return StatefulBuilder(
      builder: (context, setInnerState) {
        void add() {
          final v = ctrl.text.trim();
          if (v.isEmpty) return;
          setState(() {
            _multiSelect[key] ??= <String>{};
            _multiSelect[key]!.add(v);
          });
          ctrl.clear();
          setInnerState(() {});
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: ctrl,
              onFieldSubmitted: (_) => add(),
              decoration: InputDecoration(
                labelText: label,
                hintText: hint,
                filled: true,
                fillColor: Colors.white,
                suffixIcon: IconButton(
                  onPressed: () {
                    add();
                    setInnerState(() {});
                  },
                  icon: const Icon(Icons.add),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                      color: AppColors.border, width: 1.4),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                      color: AppColors.violet, width: 1.6),
                ),
              ),
            ),
            if (items.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: items.map((v) {
                  return Chip(
                    label: Text(v),
                    backgroundColor:
                        AppColors.violet.withValues(alpha: 0.12),
                    labelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.violet,
                    ),
                    deleteIconColor: AppColors.violet,
                    onDeleted: () {
                      setState(() => _multiSelect[key]?.remove(v));
                      setInnerState(() {});
                    },
                  );
                }).toList(),
              ),
            ],
          ],
        );
      },
    );
  }

  IconData _iconFor(String k) {
    switch (k) {
      case 'amenities':
        return Icons.star_outline;
      case 'qualifications':
        return Icons.school_outlined;
      case 'destinations':
        return Icons.explore_outlined;
      case 'vehicleModels':
        return Icons.directions_car;
      case 'services':
        return Icons.miscellaneous_services_outlined;
      default:
        return Icons.notes_outlined;
    }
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
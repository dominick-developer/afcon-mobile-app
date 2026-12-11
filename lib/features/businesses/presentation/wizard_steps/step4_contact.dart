import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/business_wizard_models.dart';
import '../../data/business_wizard_repository.dart';

class Step4Contact extends StatefulWidget {
  final BusinessWizardState state;
  final ValueChanged<BusinessWizardState> onStateChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step4Contact({
    super.key,
    required this.state,
    required this.onStateChanged,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step4Contact> createState() => _Step4ContactState();
}

class _Step4ContactState extends State<Step4Contact> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  final _repo = BusinessWizardRepository();

  final Map<int, _DayHours> _hours = {
    for (var d = 0; d < 7; d++) d: _DayHours(),
  };

  bool _saving = false;
  String? _error;

  static const _dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  @override
  void initState() {
    super.initState();
    _phoneCtrl.text = widget.state.contact?.phone ?? '';
    _emailCtrl.text = widget.state.contact?.email ?? '';
    _websiteCtrl.text = widget.state.contact?.website ?? '';
    for (final h in widget.state.hours) {
      _hours[h.dayOfWeek] = _DayHours(
        enabled: true,
        opening: h.openingTime,
        closing: h.closingTime,
      );
    }
  }

  Future<void> _pickTime(int day, bool isOpening) async {
    final current = isOpening
        ? _hours[day]!.opening
        : _hours[day]!.closing;
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.isNotEmpty ? parts[0] : '9') ?? 9,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null) return;
    final timeStr =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    setState(() {
      if (isOpening) {
        _hours[day] = _hours[day]!.copyWith(opening: timeStr);
      } else {
        _hours[day] = _hours[day]!.copyWith(closing: timeStr);
      }
    });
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
      final contact = BusinessContactData(
        phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
        website:
            _websiteCtrl.text.trim().isEmpty ? null : _websiteCtrl.text.trim(),
      );
      final hoursList = _hours.entries
          .where((e) => e.value.enabled)
          .map((e) => BusinessHourData(
                dayOfWeek: e.key,
                openingTime: e.value.opening,
                closingTime: e.value.closing,
              ))
          .toList();

      await _repo.saveStep4(
        businessId: widget.state.businessId!,
        contact: contact,
        hours: hoursList,
      );
      widget.onStateChanged(widget.state.copyWith(
        contact: contact,
        hours: hoursList,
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
            'Contact & Hours',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'How can customers reach you?',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),

          TextFormField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: _inputDec(
              hint: 'Business phone (+255...)',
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
              hint: 'Business email',
              icon: Icons.email_outlined,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _websiteCtrl,
            keyboardType: TextInputType.url,
            decoration: _inputDec(
              hint: 'Website (https://...)',
              icon: Icons.language,
            ),
          ),

          const SizedBox(height: 24),
          const Text(
            'Opening Hours',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          ...List.generate(7, (d) => _dayRow(d)),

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

  Widget _dayRow(int day) {
    final h = _hours[day]!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              _dayNames[day],
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ),
          Checkbox(
            value: h.enabled,
            activeColor: AppColors.green,
            onChanged: (v) => setState(() {
              _hours[day] = h.copyWith(enabled: v ?? false);
            }),
          ),
          if (h.enabled) ...[
            Expanded(
              child: OutlinedButton(
                onPressed: () => _pickTime(day, true),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.border),
                  foregroundColor: AppColors.ink,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Text(h.opening, style: const TextStyle(fontSize: 11)),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text('–', style: TextStyle(fontSize: 12)),
            ),
            Expanded(
              child: OutlinedButton(
                onPressed: () => _pickTime(day, false),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.border),
                  foregroundColor: AppColors.ink,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Text(h.closing, style: const TextStyle(fontSize: 11)),
              ),
            ),
          ] else
            const Expanded(
              child: Text(
                'Closed',
                style: TextStyle(
                    fontSize: 11, color: AppColors.textTertiary),
              ),
            ),
        ],
      ),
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

class _DayHours {
  final bool enabled;
  final String opening;
  final String closing;

  _DayHours({
    this.enabled = false,
    this.opening = '09:00',
    this.closing = '18:00',
  });

  _DayHours copyWith({
    bool? enabled,
    String? opening,
    String? closing,
  }) =>
      _DayHours(
        enabled: enabled ?? this.enabled,
        opening: opening ?? this.opening,
        closing: closing ?? this.closing,
      );
}
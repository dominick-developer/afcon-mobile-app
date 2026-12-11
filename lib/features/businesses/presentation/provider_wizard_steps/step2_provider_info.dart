import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/providers/current_user_provider.dart';
import '../../data/provider_wizard_models.dart';
import '../../data/provider_wizard_repository.dart';

class Step2ProviderInfo extends ConsumerStatefulWidget {
  final ProviderWizardState state;
  final ValueChanged<ProviderWizardState> onStateChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step2ProviderInfo({
    super.key,
    required this.state,
    required this.onStateChanged,
    required this.onNext,
    required this.onBack,
  });

  @override
  ConsumerState<Step2ProviderInfo> createState() =>
      _Step2ProviderInfoState();
}

class _Step2ProviderInfoState extends ConsumerState<Step2ProviderInfo> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _regCtrl = TextEditingController();
  final _repo = ProviderWizardRepository();

  ProviderType? _selectedType;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = widget.state.name ?? '';
    _descCtrl.text = widget.state.description ?? '';
    _regCtrl.text = widget.state.registrationNumber ?? '';
    _selectedType = widget.state.providerType;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedType == null) {
      setState(() => _error = 'Please select a provider type.');
      return;
    }

    final user = ref.read(currentUserProvider).valueOrNull;
    // Fall back to TZ if profile country not resolved yet.
    // TODO(PHASE-6): resolve countryIso from user.countryId via /locations.
    const countryCode = 'TZ';

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final business = await _repo.saveStep2(
        businessId: widget.state.businessId,
        name: _nameCtrl.text.trim(),
        countryCode: countryCode,
        providerType: _selectedType!,
        description: _descCtrl.text.trim().isEmpty
            ? null
            : _descCtrl.text.trim(),
        registrationNumber: _regCtrl.text.trim().isEmpty
            ? null
            : _regCtrl.text.trim(),
      );

      widget.onStateChanged(widget.state.copyWith(
        businessId: business.id,
        name: business.name,
        description: business.profile?.description,
        registrationNumber: business.registrationNumber,
        providerType: _selectedType,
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
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _regCtrl.dispose();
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
            'Provider Information',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tell us what kind of service you provide.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),

          // Provider type selector
          const Text(
            'Provider Type',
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
              children: ProviderType.values.map((t) {
                final selected = _selectedType == t;
                return InkWell(
                  onTap: () => setState(() => _selectedType = t),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.violet.withValues(alpha: 0.08)
                          : null,
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.border.withValues(alpha: 0.5),
                          width:
                              t == ProviderType.values.last ? 0 : 1,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          selected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color: selected
                              ? AppColors.violet
                              : AppColors.textTertiary,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.label,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: selected
                                      ? FontWeight.w900
                                      : FontWeight.w700,
                                  color: selected
                                      ? AppColors.violet
                                      : AppColors.ink,
                                ),
                              ),
                              Text(
                                t.description,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 20),
          _field(
            controller: _nameCtrl,
            label: 'Provider / Company Name',
            hint: 'e.g. Serengeti Safari Co.',
            icon: Icons.handshake_outlined,
            validator: (v) =>
                v == null || v.trim().length < 2 ? 'Required' : null,
          ),
          const SizedBox(height: 12),
          _field(
            controller: _regCtrl,
            label: 'Registration Number (optional)',
            hint: 'Business registration ID',
            icon: Icons.confirmation_number_outlined,
          ),
          const SizedBox(height: 12),
          _field(
            controller: _descCtrl,
            label: 'Service Description',
            hint: 'What services do you offer?',
            icon: Icons.description_outlined,
            maxLines: 4,
            validator: (v) => v == null || v.trim().isEmpty
                ? 'Please describe your services'
                : null,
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

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(
        color: AppColors.ink,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.ink, size: 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: AppColors.border, width: 1.4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: AppColors.violet, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/business_models.dart';
import '../../data/business_wizard_models.dart';
import '../../data/business_wizard_repository.dart';

class Step2BusinessInfo extends StatefulWidget {
  final BusinessWizardState state;
  final ValueChanged<BusinessWizardState> onStateChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step2BusinessInfo({
    super.key,
    required this.state,
    required this.onStateChanged,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step2BusinessInfo> createState() => _Step2BusinessInfoState();
}

class _Step2BusinessInfoState extends State<Step2BusinessInfo> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _regCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _repo = BusinessWizardRepository();

  List<BusinessCategoryOption> _categories = [];
  final Set<String> _selectedCategories = {};
  bool _saving = false;
  bool _loadingCategories = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = widget.state.name ?? '';
    _regCtrl.text = widget.state.registrationNumber ?? '';
    _descCtrl.text = widget.state.description ?? '';
    _yearCtrl.text = widget.state.yearEstablished?.toString() ?? '';
    _selectedCategories.addAll(widget.state.categoryIds);
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final list = await _repo.listCategories();
      if (!mounted) return;
      setState(() {
        _categories = list;
        _loadingCategories = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingCategories = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final year = int.tryParse(_yearCtrl.text.trim());
      final business = await _repo.saveStep2(
        businessId: widget.state.businessId,
        name: _nameCtrl.text.trim(),
        countryCode: 'TZ', // TODO: derive from user profile country
        registrationNumber:
            _regCtrl.text.trim().isEmpty ? null : _regCtrl.text.trim(),
        description:
            _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        categoryIds: _selectedCategories.toList(),
        yearEstablished: year,
      );

      widget.onStateChanged(
        widget.state.copyWith(
          businessId: business.id,
          name: business.name,
          registrationNumber: business.registrationNumber,
          description: business.profile?.description,
          categoryIds: _selectedCategories.toList(),
          yearEstablished: year,
        ),
      );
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
    _regCtrl.dispose();
    _descCtrl.dispose();
    _yearCtrl.dispose();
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
            'Business Information',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tell us about your business. This info will appear on your public profile.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          _field(
            controller: _nameCtrl,
            label: 'Business Name',
            hint: 'e.g. Kariakoo Traders',
            icon: Icons.storefront,
            validator: (v) =>
                v == null || v.trim().length < 2 ? 'Required' : null,
          ),
          const SizedBox(height: 14),
          _field(
            controller: _regCtrl,
            label: 'Registration Number (optional)',
            hint: 'Business registration ID',
            icon: Icons.confirmation_number_outlined,
          ),
          const SizedBox(height: 14),
          _field(
            controller: _descCtrl,
            label: 'Description',
            hint: 'What does your business do?',
            icon: Icons.description_outlined,
            maxLines: 4,
            validator: (v) => v == null || v.trim().isEmpty
                ? 'Please describe your business'
                : null,
          ),
          const SizedBox(height: 14),
          _field(
            controller: _yearCtrl,
            label: 'Year Established (optional)',
            hint: 'e.g. 2020',
            icon: Icons.calendar_today_outlined,
            keyboard: TextInputType.number,
          ),
          const SizedBox(height: 24),
          const Text(
            'Categories',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          if (_loadingCategories)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (_categories.isEmpty)
            const Text(
              'No categories available yet. You can continue and set them later.',
              style: TextStyle(
                  fontSize: 12, color: AppColors.textTertiary),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((c) {
                final active = _selectedCategories.contains(c.id);
                return InkWell(
                  onTap: () {
                    setState(() {
                      if (active) {
                        _selectedCategories.remove(c.id);
                      } else {
                        _selectedCategories.add(c.id);
                      }
                    });
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: active ? AppColors.green : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color:
                            active ? AppColors.green : AppColors.border,
                        width: 1.4,
                      ),
                    ),
                    child: Text(
                      c.name,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color:
                            active ? Colors.white : AppColors.ink,
                      ),
                    ),
                  ),
                );
              }).toList(),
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

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboard,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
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
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: AppColors.border, width: 1.4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: AppColors.green, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
    );
  }
}
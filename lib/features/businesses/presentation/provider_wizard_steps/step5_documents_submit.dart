import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/provider_wizard_models.dart';
import '../../data/provider_wizard_repository.dart';

class Step5DocumentsSubmit extends StatefulWidget {
  final ProviderWizardState state;
  final ValueChanged<ProviderWizardState> onStateChanged;
  final VoidCallback onBack;

  const Step5DocumentsSubmit({
    super.key,
    required this.state,
    required this.onStateChanged,
    required this.onBack,
  });

  @override
  State<Step5DocumentsSubmit> createState() => _Step5DocumentsSubmitState();
}

class _Step5DocumentsSubmitState extends State<Step5DocumentsSubmit> {
  final _repo = ProviderWizardRepository();
  final List<_Uploaded> _uploaded = [];
  bool _uploading = false;
  bool _submitting = false;
  String? _error;

  Future<void> _pickAndUpload(String documentType) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    if (file.bytes == null) {
      setState(() => _error = 'Could not read file');
      return;
    }
    if (file.size > 5 * 1024 * 1024) {
      setState(() => _error = 'File exceeds 5MB limit');
      return;
    }
    if (widget.state.businessId == null) {
      setState(() => _error = 'Complete earlier steps first.');
      return;
    }

    setState(() {
      _uploading = true;
      _error = null;
    });
    try {
      final res = await _repo.uploadDocument(
        businessId: widget.state.businessId!,
        documentType: documentType,
        file: file,
      );
      setState(() {
        _uploaded.add(_Uploaded(
          id: res['id'] as String,
          type: documentType,
          originalName: res['originalName'] as String? ?? file.name,
        ));
      });
    } catch (e) {
      setState(() =>
          _error = e.toString().replaceFirst('ApiException: ', ''));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _submit() async {
    if (_uploaded.isEmpty) {
      setState(() => _error = 'Upload at least one document before submitting.');
      return;
    }
    if (widget.state.businessId == null) {
      setState(() => _error = 'Complete earlier steps first.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await _repo.submitForReview(widget.state.businessId!);
      if (!mounted) return;
      context.go('/provider/dashboard');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Provider profile submitted for verification. You can now use the dashboard.'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      setState(() =>
          _error = e.toString().replaceFirst('ApiException: ', ''));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Documents & Submit',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Upload verification documents for your provider profile.',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),

        _uploadTile('Operating License',
            () => _pickAndUpload('Operating License')),
        const SizedBox(height: 10),
        _uploadTile('Business Registration',
            () => _pickAndUpload('Business Registration')),
        const SizedBox(height: 10),
        _uploadTile('Tourism / Transport Permit',
            () => _pickAndUpload('Permit')),
        const SizedBox(height: 10),
        _uploadTile('Professional Qualification',
            () => _pickAndUpload('Qualification')),
        const SizedBox(height: 10),
        _uploadTile('Other Document', () => _pickAndUpload('Other')),

        if (_uploading) ...[
          const SizedBox(height: 16),
          const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ],

        if (_uploaded.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text(
            'Uploaded Documents',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          ..._uploaded.map((d) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.green.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.green.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle,
                        color: AppColors.green, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(d.type,
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900)),
                          Text(
                            d.originalName,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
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

        const SizedBox(height: 24),
        const Text(
          'Summary',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _row('Provider', widget.state.name ?? '—'),
              _row('Type', widget.state.providerType?.label ?? '—'),
              _row('Registration',
                  widget.state.registrationNumber ?? '—'),
              _row('Address', widget.state.location?.address ?? '—'),
              _row(
                  'Coverage',
                  widget.state.coverageAreas.isEmpty
                      ? '—'
                      : '${widget.state.coverageAreas.length} areas'),
              _row('Contact',
                  widget.state.contact?.phone ?? '—'),
              _row('Service details',
                  '${widget.state.providerDetails.keys.length} fields'),
              _row('Documents', '${_uploaded.length} uploaded'),
            ],
          ),
        ),

        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed:
                    (_submitting || _uploading) ? null : widget.onBack,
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
                onPressed: _submitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.violet,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                  shape: const StadiumBorder(),
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Text(
                        'Submit for Review',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w900),
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _uploadTile(String label, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(Icons.upload_file,
                  color: AppColors.violet, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right,
                  color: AppColors.textTertiary, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textTertiary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Uploaded {
  final String id;
  final String type;
  final String originalName;

  _Uploaded({
    required this.id,
    required this.type,
    required this.originalName,
  });
}
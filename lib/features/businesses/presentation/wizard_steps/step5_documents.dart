import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/business_wizard_models.dart';
import '../../data/business_wizard_repository.dart';

class Step5Documents extends StatefulWidget {
  final BusinessWizardState state;
  final ValueChanged<BusinessWizardState> onStateChanged;
  final VoidCallback onBack;

  const Step5Documents({
    super.key,
    required this.state,
    required this.onStateChanged,
    required this.onBack,
  });

  @override
  State<Step5Documents> createState() => _Step5DocumentsState();
}

class _Step5DocumentsState extends State<Step5Documents> {
  final _repo = BusinessWizardRepository();

  final List<_UploadedDoc> _uploaded = [];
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
      final result = await _repo.uploadDocument(
        businessId: widget.state.businessId!,
        documentType: documentType,
        file: file,
      );
      setState(() {
        _uploaded.add(_UploadedDoc(
          id: result['id'] as String,
          type: documentType,
          originalName: result['originalName'] as String? ?? file.name,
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
      // Navigate to dashboard
      context.go('/business/dashboard');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Business submitted for verification. You can now use the dashboard.'),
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
          'Upload at least one verification document, then submit for review.',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 24),

        // Upload buttons
        _uploadTile(
          label: 'Business License',
          onTap: _uploading ? null : () => _pickAndUpload('Business License'),
        ),
        const SizedBox(height: 10),
        _uploadTile(
          label: 'Registration Certificate',
          onTap: _uploading
              ? null
              : () => _pickAndUpload('Registration Certificate'),
        ),
        const SizedBox(height: 10),
        _uploadTile(
          label: 'Tax Identification',
          onTap: _uploading
              ? null
              : () => _pickAndUpload('Tax Identification'),
        ),
        const SizedBox(height: 10),
        _uploadTile(
          label: 'Other Document',
          onTap:
              _uploading ? null : () => _pickAndUpload('Other'),
        ),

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
                          Text(
                            d.type,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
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
              _sumRow('Business', widget.state.name ?? '—'),
              _sumRow('Registration',
                  widget.state.registrationNumber ?? '—'),
              _sumRow('Description',
                  widget.state.description ?? '—'),
              _sumRow('Categories',
                  widget.state.categoryIds.isEmpty
                      ? '—'
                      : '${widget.state.categoryIds.length} selected'),
              _sumRow('Address',
                  widget.state.location?.address ?? '—'),
              _sumRow('Phone', widget.state.contact?.phone ?? '—'),
              _sumRow('Email', widget.state.contact?.email ?? '—'),
              _sumRow('Hours', widget.state.hours.isEmpty
                  ? '—'
                  : '${widget.state.hours.length} days set'),
              _sumRow('Documents', '${_uploaded.length} uploaded'),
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
                  backgroundColor: AppColors.green,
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

  Widget _uploadTile({required String label, VoidCallback? onTap}) {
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
                  color: AppColors.green, size: 22),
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

  Widget _sumRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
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

class _UploadedDoc {
  final String id;
  final String type;
  final String originalName;

  _UploadedDoc({
    required this.id,
    required this.type,
    required this.originalName,
  });
}
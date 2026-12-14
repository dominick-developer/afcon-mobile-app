import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_widgets.dart';
import '../data/auth_repository.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String? email;
  final String? phone;
  final String accountType;
  final String dashboardDestination;

  const OtpVerificationScreen({
    super.key,
    this.email,
    this.phone,
    required this.accountType,
    required this.dashboardDestination,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  bool _verifying = false;
  bool _resending = false;
  String? _error;
  int _resendCooldown = 0;
  Timer? _timer;

  bool get _hasEmail => widget.email != null && widget.email!.trim().isNotEmpty;
  bool get _hasPhone => widget.phone != null && widget.phone!.trim().isNotEmpty;
  bool get _hasBoth => _hasEmail && _hasPhone;

  bool get _isEmailTab {
    if (_hasBoth) return _tabController.index == 0;
    return _hasEmail;
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _hasBoth ? 2 : 1,
      vsync: this,
    );
    _tabController.addListener(() {
      if (mounted) {
        setState(() => _error = null);
      }
    });
    _startCooldown();
  }

  void _startCooldown() {
    setState(() => _resendCooldown = 60);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_resendCooldown <= 0) {
        t.cancel();
        return;
      }
      if (mounted) setState(() => _resendCooldown--);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _verify() async {
    final code = _isEmailTab ? _emailCtrl.text.trim() : _phoneCtrl.text.trim();
    if (code.length < 4) {
      setState(() => _error = 'Enter the ${code.isEmpty ? "6" : "full"} digit code');
      return;
    }

    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      final repo = AuthRepository();
      if (_isEmailTab) {
        await repo.verifyEmail(code);
      } else {
        await repo.verifyPhone(code);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEmailTab ? 'Email verified!' : 'Phone verified!',
          ),
          backgroundColor: AppColors.success,
        ),
      );

      // Proceed immediately once EITHER email or phone is verified
      context.go(widget.dashboardDestination);
    } catch (e) {
      if (!mounted) return;
      setState(() =>
          _error = e.toString().replaceFirst('ApiException: ', ''));
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _resend() async {
    if (_resendCooldown > 0) return;
    setState(() {
      _resending = true;
      _error = null;
    });
    try {
      await AuthRepository().resendOtp(
        channel: _isEmailTab ? 'email' : 'phone',
      );
      _startCooldown();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('New code sent. Check your inbox / SMS.'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() =>
          _error = e.toString().replaceFirst('ApiException: ', ''));
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  void _skipForNow() {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _hasBoth
                ? 'Please verify either your email or phone number to continue.'
                : 'Account verification is required to continue.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pale,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Center(child: BrandMark(size: 90)),
              const SizedBox(height: 14),
              const Center(
                child: Text(
                  'AFCON PAMOJA 2027',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 38),
              const Text(
                'Verify your account',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                _hasBoth
                    ? (_isEmailTab
                        ? 'Choose Email or Phone • Code sent to ${widget.email}'
                        : 'Choose Email or Phone • SMS sent to ${widget.phone}')
                    : (_isEmailTab
                        ? 'We sent a code to ${widget.email ?? "your email"}'
                        : 'We sent an SMS to ${widget.phone ?? "your phone"}'),
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),

              if (_hasBoth) ...[
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    onTap: (_) => setState(() => _error = null),
                    labelColor: AppColors.green,
                    unselectedLabelColor: AppColors.textTertiary,
                    indicatorColor: AppColors.green,
                    indicatorWeight: 3,
                    labelStyle: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w900),
                    tabs: const [
                      Tab(text: 'Email'),
                      Tab(text: 'Phone'),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
              ],

              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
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

              if (_isEmailTab)
                _codeField(_emailCtrl, hint: '6-digit email code')
              else
                _codeField(_phoneCtrl, hint: '6-digit SMS code'),

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 57,
                child: ElevatedButton(
                  onPressed: _verifying ? null : _verify,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  child: _verifying
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white),
                        )
                      : Text(
                          _isEmailTab ? 'Verify Email' : 'Verify Phone',
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w900),
                        ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Didn't receive it? ",
                    style: TextStyle(
                        fontSize: 13, color: AppColors.textSecondary),
                  ),
                  TextButton(
                    onPressed:
                        (_resendCooldown > 0 || _resending) ? null : _resend,
                    child: _resending
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _resendCooldown > 0
                                ? 'Resend in ${_resendCooldown}s'
                                : 'Resend code',
                            style: TextStyle(
                              color: _resendCooldown > 0
                                  ? AppColors.textTertiary
                                  : AppColors.green,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: _skipForNow,
                  child: Text(
                    _hasBoth
                        ? 'Verify email or phone to continue'
                        : 'Verification required',
                    style: const TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _codeField(TextEditingController ctrl, {required String hint}) {
    return TextField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      maxLength: 6,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w900,
        letterSpacing: 12,
        color: AppColors.ink,
      ),
      decoration: InputDecoration(
        counterText: '',
        hintText: '••••••',
        hintStyle: const TextStyle(
          fontSize: 28,
          letterSpacing: 12,
          color: AppColors.textTertiary,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide:
              const BorderSide(color: AppColors.border, width: 1.4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide:
              const BorderSide(color: AppColors.green, width: 1.8),
        ),
      ),
    );
  }
}

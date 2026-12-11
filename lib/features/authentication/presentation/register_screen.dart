import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_widgets.dart';
import '../../authentication/data/auth_repository.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _S();
}

class _S extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  String _role = 'Fan';
  String _dialCode = '+255';
  bool _showPass = false;
  bool _terms = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_terms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the terms.')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final country = _dialCode == '+255'
          ? 'TZ'
          : _dialCode == '+254'
              ? 'KE'
              : 'UG';
      final accountType = _role.toUpperCase();

      final auth = await AuthRepository().register(
        email: _email.text.trim(),
        phone: '$_dialCode${_phone.text.trim()}',
        password: _pass.text,
        fullName: _name.text.trim(),
        countryCode: country,
        accountType: accountType,
      );

      if (!mounted) return;

      final email = auth.user.email;
      final phone = auth.user.phone;
      final dest = auth.user.dashboardDestination ?? '/home';
      final acctType = auth.user.accountType ?? 'fan';

      if (email == null && phone == null) {
        context.go(dest);
        return;
      }

      final q = <String, String>{
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
        'accountType': acctType,
        'dest': dest,
      };
      final query = q.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      context.go('/auth/verify?$query');
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('ApiException: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pale,
      body: Column(
        children: [
          SizedBox(
            height: 300,
            child: Stack(fit: StackFit.expand, children: [
              Image.asset('assets/images/signup_stadium.jpg',
                  fit: BoxFit.cover, alignment: Alignment.center),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x22031A43),
                      Color(0x10031A43),
                      Color(0x88031A43)
                    ],
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(17, 10, 17, 0),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    RoundBack(onTap: () => context.pop()),
                    const Spacer(),
                    const BrandMark(size: 70),
                    const SizedBox(width: 8),
                    const BrandName(size: 24),
                    const Spacer(),
                    const SizedBox(width: 42),
                  ]),
                ),
              ),
              const Align(alignment: Alignment.bottomCenter, child: GreenWave()),
            ]),
          ),
          Expanded(
            child: Container(
              color: AppColors.pale,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(25, 7, 25, 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Create Account',
                          style: TextStyle(
                              color: AppColors.ink,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.9)),
                      const SizedBox(height: 5),
                      const Text('Join millions of fans and explore more',
                          style: TextStyle(
                              color: AppColors.ink,
                              fontSize: 16,
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 20),
                      _RoleCards(
                          selected: _role,
                          onSelect: (v) => setState(() => _role = v)),
                      const SizedBox(height: 20),
                      if (_error != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(_error!,
                              style: const TextStyle(
                                  color: Colors.red, fontSize: 12)),
                        ),
                      _FormInput(
                          controller: _name,
                          hint: 'Full Name',
                          icon: Icons.person,
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Enter your full name'
                              : null),
                      const SizedBox(height: 12),
                      _FormInput(
                          controller: _email,
                          hint: 'Email Address',
                          icon: Icons.email,
                          keyboard: TextInputType.emailAddress,
                          validator: (v) =>
                              v == null || !v.contains('@') ? 'Enter a valid email' : null),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                          child: _FormInput(
                              controller: _phone,
                              hint: 'Phone Number',
                              icon: Icons.phone,
                              keyboard: TextInputType.phone,
                              validator: (v) => v == null || v.length < 7
                                  ? 'Enter a valid phone number'
                                  : null),
                        ),
                        const SizedBox(width: 8),
                        _DialCodePicker(
                            value: _dialCode,
                            onChanged: (v) => setState(() => _dialCode = v)),
                      ]),
                      const SizedBox(height: 12),
                      _FormInput(
                          controller: _pass,
                          hint: 'Password',
                          icon: Icons.lock,
                          obscure: !_showPass,
                          suffix: IconButton(
                            onPressed: () => setState(() => _showPass = !_showPass),
                            icon: Icon(_showPass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                color: const Color(0xFF6C7590)),
                          ),
                          validator: (v) => v == null || v.length < 8
                              ? 'Use at least 8 characters'
                              : null),
                      const SizedBox(height: 12),
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        SizedBox(
                          width: 25,
                          height: 25,
                          child: Checkbox(
                            value: _terms,
                            activeColor: AppColors.green,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5)),
                            onChanged: (v) =>
                                setState(() => _terms = v ?? false),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Text.rich(TextSpan(
                              style: TextStyle(
                                  color: AppColors.ink,
                                  fontSize: 12,
                                  height: 1.3),
                              children: [
                                TextSpan(text: 'I agree to the '),
                                TextSpan(
                                    text: 'Terms & Conditions',
                                    style: TextStyle(
                                        color: AppColors.green,
                                        fontWeight: FontWeight.w900)),
                                TextSpan(text: '\nand '),
                                TextSpan(
                                    text: 'Privacy Policy',
                                    style: TextStyle(
                                        color: AppColors.green,
                                        fontWeight: FontWeight.w900)),
                              ],
                            )),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        height: 57,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _register,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.green,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: const StadiumBorder()),
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2.5, color: Colors.white))
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('Create Account',
                                        style: TextStyle(
                                            fontSize: 17, fontWeight: FontWeight.w900)),
                                    SizedBox(width: 20),
                                    Icon(Icons.arrow_forward_rounded, size: 23),
                                  ]),
                        ),
                      ),
                      const SizedBox(height: 15),
                      const SocialDivider(label: 'or sign up with', dark: false),
                      const SizedBox(height: 12),
                      const SocialRow(dark: false),
                      const SizedBox(height: 7),
                      Center(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text('Already have an account? ',
                                style: TextStyle(
                                    color: AppColors.ink, fontSize: 13)),
                            TextButton(
                              onPressed: () => context.pushReplacement('/login'),
                              child: const Text('Sign In',
                                  style: TextStyle(
                                      color: AppColors.green,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// WIDGETS
// ============================================================

class _RoleCards extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;
  const _RoleCards({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    const roles = [
      ('Fan', Icons.person),
      ('Business', Icons.business_center),
      ('Provider', Icons.storefront),
    ];
    return Row(children: roles.map((r) {
      final active = selected == r.$1;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: () => onSelect(r.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 54,
              decoration: BoxDecoration(
                color: active ? AppColors.green : const Color(0xFFF0F2FA),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                    color: active ? AppColors.green : const Color(0xFFDDE2F0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(r.$2,
                      size: 18, color: active ? Colors.white : AppColors.ink),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(r.$1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: active ? Colors.white : AppColors.ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }).toList());
  }
}

class _FormInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType keyboard;
  final bool obscure;
  final Widget? suffix;
  final String? Function(String?)? validator;
  const _FormInput({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboard = TextInputType.text,
    this.obscure = false,
    this.suffix,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      obscureText: obscure,
      validator: validator,
      style: const TextStyle(
          color: AppColors.ink, fontSize: 15, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF77819E), fontSize: 15),
        prefixIcon: Icon(icon, color: AppColors.ink, size: 21),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: Color(0xFFDCE2F1), width: 1.4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: AppColors.green, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}

class _DialCodePicker extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const _DialCodePicker({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDCE2F1), width: 1.4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.ink),
          items: const [
            DropdownMenuItem(value: '+255', child: Text('TZ +255')),
            DropdownMenuItem(value: '+254', child: Text('KE +254')),
            DropdownMenuItem(value: '+256', child: Text('UG +256')),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
          style: const TextStyle(
              color: AppColors.ink, fontSize: 13, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
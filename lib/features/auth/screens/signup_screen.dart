import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/validators.dart';
import '../../../core/constants/app_constants.dart';
import '../../../services/auth_service.dart';
import '../widgets/auth_widgets.dart';
import '../../dashboard/screens/dashboard_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  String? _selectedRole;
  bool _termsAccepted = false;
  bool _isLoading = false;
  int _passwordStrength = 0;
  int _currentStep = 0;

  final List<FocusNode> _focusNodes = List.generate(7, (_) => FocusNode());

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _companyCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    for (final fn in _focusNodes) {
      fn.dispose();
    }
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_termsAccepted) {
      _showSnack('Please accept the Terms & Conditions', AppColors.warning);
      return;
    }

    setState(() => _isLoading = true);

    final result = await AuthService.register({
      'fullName': _fullNameCtrl.text.trim(),
      'username': _usernameCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim(),
      'company': _companyCtrl.text.trim(),
      'role': _selectedRole,
      'password': _passwordCtrl.text,
    });

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      _showSnack('Account created successfully! 🎉', AppColors.success);
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => DashboardScreen(userData: result['data'] as Map<String, dynamic>),
        ),
      );
    } else {
      _showSnack(result['message'] as String, AppColors.error);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w500)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: Responsive.isMobile(context)
          ? AppBar(
              backgroundColor: AppColors.bgDark,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textSecondary, size: 18),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                'Create Account',
                style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
              ),
              elevation: 0,
            )
          : null,
      body: SafeArea(
        child: isDesktop ? _buildDesktopLayout() : _buildMobileLayout(),
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        // Left brand panel
        Expanded(
          flex: 4,
          child: _buildBrandPanel(),
        ),
        // Right form panel
        Expanded(
          flex: 6,
          child: Container(
            color: AppColors.bgCard,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 48),
              child: Column(
                children: [
                  // Back button on desktop
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textSecondary, size: 16),
                      ),
                      Text(
                        'Back to Login',
                        style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: _buildFormContent(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: _buildFormContent(),
    );
  }

  Widget _buildBrandPanel() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, Color(0xFF0A1628)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -60,
            right: -60,
            child: _circle(220, AppColors.secondary.withOpacity(0.08)),
          ),
          Positioned(
            bottom: -80,
            left: -40,
            child: _circle(260, AppColors.accent.withOpacity(0.06)),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const ERPLogo(size: 60),
                  const SizedBox(height: 32),
                  Text(
                    'Join ERP Mall\nToday',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: AppColors.textPrimary,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 16),
                  Text(
                    'Start your 30-day free trial.\nNo credit card required.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ).animate().fadeIn(delay: 300.ms),
                  const SizedBox(height: 40),
                  ..._buildBenefits(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBenefits() {
    final items = [
      '✅  Free 30-day trial',
      '✅  No setup fees',
      '✅  Cancel anytime',
      '✅  24/7 support',
      '✅  Enterprise security',
    ];
    return items.asMap().entries.map((e) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          e.value,
          style: GoogleFonts.inter(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
      ).animate().fadeIn(delay: (400 + e.key * 80).ms).slideX(begin: -0.1, end: 0);
    }).toList();
  }

  Widget _circle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }

  Widget _buildFormContent() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Create Your Account',
            style: GoogleFonts.inter(
              color: AppColors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
          ).animate().fadeIn(duration: 400.ms),
          const SizedBox(height: 6),
          Text(
            'Fill in the details below to get started',
            style: GoogleFonts.inter(color: AppColors.textMuted, fontSize: 14),
          ).animate().fadeIn(delay: 100.ms),
          const SizedBox(height: 28),

          // ── Personal Information ─────────────────────────────────────
          _SectionHeader(title: 'Personal Information', icon: Icons.person_outline_rounded),
          const SizedBox(height: 14),

          // Responsive row: Full Name | Username
          _ResponsiveRow(
            children: [
              ERPTextField(
                label: 'Full Name *',
                hint: 'John Doe',
                controller: _fullNameCtrl,
                prefixIcon: Icons.badge_outlined,
                focusNode: _focusNodes[0],
                textInputAction: TextInputAction.next,
                validator: Validators.validateFullName,
                onSubmitted: (_) => _focusNodes[1].requestFocus(),
              ),
              ERPTextField(
                label: 'Username *',
                hint: 'johndoe',
                controller: _usernameCtrl,
                prefixIcon: Icons.alternate_email_rounded,
                focusNode: _focusNodes[1],
                textInputAction: TextInputAction.next,
                validator: Validators.validateUsername,
                onSubmitted: (_) => _focusNodes[2].requestFocus(),
              ),
            ],
          ).animate().fadeIn(delay: 150.ms),
          const SizedBox(height: 14),

          // Responsive row: Email | Phone
          _ResponsiveRow(
            children: [
              ERPTextField(
                label: 'Email Address *',
                hint: 'john@company.com',
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_outlined,
                focusNode: _focusNodes[2],
                textInputAction: TextInputAction.next,
                validator: Validators.validateEmail,
                onSubmitted: (_) => _focusNodes[3].requestFocus(),
              ),
              ERPTextField(
                label: 'Phone Number *',
                hint: '+91 9876543210',
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_outlined,
                focusNode: _focusNodes[3],
                textInputAction: TextInputAction.next,
                validator: Validators.validatePhone,
                onSubmitted: (_) => _focusNodes[4].requestFocus(),
              ),
            ],
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 20),

          // ── Company Information ─────────────────────────────────────
          _SectionHeader(title: 'Company Information', icon: Icons.business_outlined),
          const SizedBox(height: 14),

          _ResponsiveRow(
            children: [
              ERPTextField(
                label: 'Company Name *',
                hint: 'Acme Corp',
                controller: _companyCtrl,
                prefixIcon: Icons.apartment_rounded,
                focusNode: _focusNodes[4],
                textInputAction: TextInputAction.next,
                validator: Validators.validateCompanyName,
              ),
              _RoleDropdown(
                selectedRole: _selectedRole,
                onChanged: (v) => setState(() => _selectedRole = v),
              ),
            ],
          ).animate().fadeIn(delay: 250.ms),
          const SizedBox(height: 20),

          // ── Security ─────────────────────────────────────────────────
          _SectionHeader(title: 'Security', icon: Icons.security_rounded),
          const SizedBox(height: 14),

          ERPTextField(
            label: 'Password *',
            hint: '••••••••',
            controller: _passwordCtrl,
            isPassword: true,
            prefixIcon: Icons.lock_outline_rounded,
            focusNode: _focusNodes[5],
            textInputAction: TextInputAction.next,
            validator: Validators.validatePassword,
            onChanged: (v) => setState(
              () => _passwordStrength = Validators.getPasswordStrength(v),
            ),
            onSubmitted: (_) => _focusNodes[6].requestFocus(),
          ).animate().fadeIn(delay: 300.ms),
          PasswordStrengthBar(strength: _passwordStrength),
          const SizedBox(height: 14),

          ERPTextField(
            label: 'Confirm Password *',
            hint: '••••••••',
            controller: _confirmPasswordCtrl,
            isPassword: true,
            prefixIcon: Icons.lock_outline_rounded,
            focusNode: _focusNodes[6],
            textInputAction: TextInputAction.done,
            validator: (v) => Validators.validateConfirmPassword(v, _passwordCtrl.text),
            onSubmitted: (_) => _handleRegister(),
          ).animate().fadeIn(delay: 320.ms),
          const SizedBox(height: 8),

          // Password requirements
          _PasswordRequirements(password: _passwordCtrl.text),
          const SizedBox(height: 20),

          // Terms checkbox
          _TermsCheckbox(
            value: _termsAccepted,
            onChanged: (v) => setState(() => _termsAccepted = v ?? false),
          ).animate().fadeIn(delay: 380.ms),
          const SizedBox(height: 24),

          // Register button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleRegister,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 0,
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : Text(
                      'Create Account',
                      style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
            ),
          ).animate().fadeIn(delay: 420.ms),
          const SizedBox(height: 16),

          // Login link
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              children: [
                Text(
                  'Already have an account? ',
                  style: GoogleFonts.inter(color: AppColors.textMuted, fontSize: 14),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text(
                    'Sign In',
                    style: GoogleFonts.inter(
                      color: AppColors.accent,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.accent,
                    ),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 450.ms),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ─── Supporting widgets ────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.accent, size: 16),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.inter(
            color: AppColors.accent,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(child: Divider(color: AppColors.border)),
      ],
    );
  }
}

class _ResponsiveRow extends StatelessWidget {
  final List<Widget> children;

  const _ResponsiveRow({required this.children});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 700;
    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children.asMap().entries.map((e) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: e.key > 0 ? 12 : 0),
              child: e.value,
            ),
          );
        }).toList(),
      );
    }
    return Column(
      children: children.asMap().entries.map((e) {
        return Padding(
          padding: EdgeInsets.only(top: e.key > 0 ? 14 : 0),
          child: e.value,
        );
      }).toList(),
    );
  }
}

class _RoleDropdown extends StatelessWidget {
  final String? selectedRole;
  final ValueChanged<String?> onChanged;

  const _RoleDropdown({required this.selectedRole, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Role *',
          style: GoogleFonts.inter(
            color: AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: selectedRole,
          onChanged: onChanged,
          validator: Validators.validateRole,
          style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 14),
          dropdownColor: AppColors.bgSurface,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textMuted),
          hint: Text(
            'Select role',
            style: GoogleFonts.inter(color: AppColors.textHint, fontSize: 13),
          ),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.work_outline_rounded, color: AppColors.textMuted, size: 18),
            filled: true,
            fillColor: AppColors.bgSurface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.accent, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.error),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            errorStyle: GoogleFonts.inter(color: AppColors.error, fontSize: 11.5),
          ),
          items: AppConstants.userRoles.map((role) {
            return DropdownMenuItem(
              value: role,
              child: Text(role, style: GoogleFonts.inter(fontSize: 14)),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _PasswordRequirements extends StatelessWidget {
  final String password;

  const _PasswordRequirements({required this.password});

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();
    final requirements = [
      ('At least 8 characters', password.length >= 8),
      ('Uppercase letter (A-Z)', RegExp(r'[A-Z]').hasMatch(password)),
      ('Lowercase letter (a-z)', RegExp(r'[a-z]').hasMatch(password)),
      ('Number (0-9)', RegExp(r'[0-9]').hasMatch(password)),
      ('Special character (!@#\$...)', RegExp(r'[!@#\$&*~%^()_\-+=]').hasMatch(password)),
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: requirements.map((req) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                req.$2 ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                color: req.$2 ? AppColors.success : AppColors.textMuted,
                size: 13,
              ),
              const SizedBox(width: 4),
              Text(
                req.$1,
                style: GoogleFonts.inter(
                  color: req.$2 ? AppColors.success : AppColors.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _TermsCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?> onChanged;

  const _TermsCheckbox({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.accent,
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Wrap(
            children: [
              Text(
                'I agree to the ',
                style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 13),
              ),
              GestureDetector(
                onTap: () {},
                child: Text(
                  'Terms of Service',
                  style: GoogleFonts.inter(
                    color: AppColors.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.accent,
                  ),
                ),
              ),
              Text(
                ' and ',
                style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 13),
              ),
              GestureDetector(
                onTap: () {},
                child: Text(
                  'Privacy Policy',
                  style: GoogleFonts.inter(
                    color: AppColors.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import '../data/translations.dart';
import '../services/flood_api_service.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'home_map_screen.dart';
import '../widgets/wave_background.dart';

class SignupScreen extends StatefulWidget {
  final bool isTaglish;
  final bool isDarkMode;

  const SignupScreen({
    super.key,
    required this.isTaglish,
    required this.isDarkMode,
  });

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _step0Key = GlobalKey<FormState>();
  final _step1Key = GlobalKey<FormState>();
  final _step2Key = GlobalKey<FormState>();

  int _currentStep = 0;
  final int _totalSteps = 3;

  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _firstNameCtrl = TextEditingController();
  final TextEditingController _lastNameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();

  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _confirmPasswordCtrl = TextEditingController();

  // Verification & Location Controllers
  final TextEditingController _otpCtrl = TextEditingController();
  final TextEditingController _streetCtrl = TextEditingController();
  final TextEditingController _addressLine2Ctrl = TextEditingController();

  String? _selectedBarangay;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToTerms = false;
  bool _isSuccess = false;
  bool _isOtpVerified = false;

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _otpCtrl.dispose();
    _streetCtrl.dispose();
    _addressLine2Ctrl.dispose();
    super.dispose();
  }

  String _t(String key) {
    return Translations.texts[key]?[widget.isTaglish ? "tl" : "en"] ?? key;
  }

  bool _isStrongPassword(String password) {
    final regex = RegExp(
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&]).{8,}$',
    );
    return regex.hasMatch(password);
  }

  void _verifyOtp() {
    if (_step1Key.currentState!.validate()) {
      setState(() {
        _isOtpVerified = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isTaglish
              ? "Matagumpay na na-verify!"
              : "Verified successfully!"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _nextStep() {
    FocusScope.of(context).unfocus();
    if (_currentStep == 0) {
      if (_step0Key.currentState!.validate()) {
        if (_agreedToTerms) {
          setState(() => _currentStep++);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.isTaglish
                  ? "Kailangan mong sumang-ayon sa mga kasunduan."
                  : "You must agree to the Terms and Privacy Policy."),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } else if (_currentStep == 1) {
      if (_step1Key.currentState!.validate()) setState(() => _currentStep++);
    } else if (_currentStep == 2) {
      if (_step2Key.currentState!.validate()) _handleSignup();
    }
  }

  void _prevStep() {
    FocusScope.of(context).unfocus();
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    } else {
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeMapScreen()),
        );
      }
    }
  }

  void _handleSignup() async {
    // Combine location fields
    String finalBarangay = _selectedBarangay ?? "Unknown";
    String line2 = _addressLine2Ctrl.text.trim();
    String fullAddress =
        "${_streetCtrl.text.trim()}${line2.isNotEmpty ? ' $line2' : ''}, $finalBarangay, Marikina City";

    String email = _emailCtrl.text.trim();
    String phone = _phoneCtrl.text.trim();
    String firstName = _firstNameCtrl.text.trim();
    String lastName = _lastNameCtrl.text.trim();
    String username = email.split('@')[0];

    try {
      // Step 1: Create the user in Firebase Authentication
      final userCredential = await AuthService().signUp(
        email,
        _passwordCtrl.text,
        finalBarangay,
      );

      final newUser = userCredential?.user;

      if (newUser != null && newUser.email != null) {
        // Step 2: Save the user's profile to your MongoDB backend via the Flask API
        await FloodApiService.saveUserProfile(
          uid: newUser.uid,
          email: newUser.email!,
          barangay: finalBarangay,
          firstName: firstName,
          lastName: lastName,
          username: username,
          phone: phone,
          address: fullAddress,
        );

        // If all successful, show the success animation
        setState(() {
          _isSuccess = true;
        });

        // Automatically navigate away after success animation.
        Future.delayed(const Duration(seconds: 3), () async {
          if (mounted) {
            // Sign out the newly created user to force manual login
            // Note: Change to .logout() if your method is named differently
            await AuthService().logout();

            // Prevent black screen by clearing the navigation stack and pushing the LoginScreen
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) => LoginScreen(
                  isTaglish: widget.isTaglish,
                  isDarkMode: widget.isDarkMode,
                ),
              ),
              (route) => false,
            );
          }
        });
      } else {
        throw Exception(widget.isTaglish
            ? "Nabigo ang paggawa ng account. Maaaring nagamit na ang email."
            : "Account creation failed. The email might already be in use.");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst("Exception: ", "")),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkMode;
    final bgColor = isDark ? const Color(0xFF1A2B3C) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A2B3C);

    if (_isSuccess) {
      return Scaffold(
        backgroundColor: bgColor,
        body: Stack(children: [
          WaveBackground(isDarkMode: isDark),
          Center(child: _buildSuccessContent(isDark)),
        ]),
      );
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor),
          onPressed: _prevStep,
        ),
      ),
      body: Stack(
        children: [
          WaveBackground(isDarkMode: isDark),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 16),
                  child: _buildProgressIndicator(),
                ),
                _buildStepHeader(_currentStep),
                Expanded(
                  child: IndexedStack(
                    index: _currentStep,
                    children: [
                      _buildStep0(),
                      _buildStep1(),
                      _buildStep2(),
                    ],
                  ),
                ),
                _buildBottomControls(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_totalSteps, (index) {
        final isActive = _currentStep >= index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: isActive ? 32 : 12,
          decoration: BoxDecoration(
            color: isActive
                ? const Color(0xFF3784DF)
                : (widget.isDarkMode ? Colors.white24 : Colors.grey[300]),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Widget _buildStepHeader(int stepIndex) {
    final isDark = widget.isDarkMode;
    final textColor = isDark ? Colors.white : const Color(0xFF1A2B3C);
    final subTextColor = isDark ? Colors.white70 : Colors.black54;

    String title = "";
    String subtitle = "";
    IconData stepIcon = Icons.person_add_rounded;

    if (stepIndex == 0) {
      title = widget.isTaglish ? "Gumawa ng Account" : "Account Setup";
      subtitle = widget.isTaglish ? "Simulan natin" : "Let's get started";
      stepIcon = Icons.person_add_alt_1_rounded;
    } else if (stepIndex == 1) {
      title = widget.isTaglish ? "Beripikasyon" : "Verification";
      subtitle =
          widget.isTaglish ? "Kumpirmahin ang detalye" : "Prove you're human";
      stepIcon = Icons.verified_user_rounded;
    } else if (stepIndex == 2) {
      title = widget.isTaglish ? "Lokasyon" : "Your Location";
      subtitle = widget.isTaglish
          ? "Saan ka sa Marikina?"
          : "Where in Marikina do you live?";
      stepIcon = Icons.location_on_rounded;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Column(
        key: ValueKey<int>(stepIndex),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF3784DF).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(stepIcon, size: 36, color: const Color(0xFF3784DF)),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 28, fontWeight: FontWeight.w900, color: textColor),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: subTextColor),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // Centralized wrapper to ensure all form steps are perfectly centered vertically
  Widget _buildCenteredStepForm(
      {required Key key, required List<Widget> children}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
            child: IntrinsicHeight(
              child: Form(
                key: key,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: children,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStep0() {
    final isDark = widget.isDarkMode;
    return _buildCenteredStepForm(
      key: _step0Key,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: _firstNameCtrl,
                label: _t("firstName"),
                icon: Icons.person_outline,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildTextField(
                controller: _lastNameCtrl,
                label: _t("lastName"),
                icon: Icons.person_outline,
                isDark: isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _emailCtrl,
          label: "Email",
          icon: Icons.email_outlined,
          isDark: isDark,
          inputType: TextInputType.emailAddress,
          validator: (val) {
            if (val == null || val.isEmpty) return "Required";
            if (!val.contains('@')) return "Enter a valid email";
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _phoneCtrl,
          label: widget.isTaglish ? "Numero ng Telepono" : "Phone Number",
          icon: Icons.phone_outlined,
          isDark: isDark,
          inputType: TextInputType.phone,
          validator: (val) {
            if (val == null || val.isEmpty) return "Required";
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _passwordCtrl,
          label: _t("password"),
          icon: Icons.lock_outline_rounded,
          isDark: isDark,
          isPassword: true,
          obscureText: _obscurePassword,
          onTogglePassword: () =>
              setState(() => _obscurePassword = !_obscurePassword),
          validator: (val) {
            if (val == null || val.isEmpty) return "Required";
            if (!_isStrongPassword(val))
              return "Use 8+ chars with upper, lower, number & symbol";
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _confirmPasswordCtrl,
          label: _t("confirmPassword"),
          icon: Icons.lock_outline_rounded,
          isDark: isDark,
          isPassword: true,
          obscureText: _obscureConfirmPassword,
          onTogglePassword: () => setState(
              () => _obscureConfirmPassword = !_obscureConfirmPassword),
          validator: (val) {
            if (val != _passwordCtrl.text) return "Passwords do not match";
            return null;
          },
        ),
        const SizedBox(height: 24),
        // Compact Agreement Checkbox
        _buildCompactAgreement(),
      ],
    );
  }

  Widget _buildStep1() {
    final isDark = widget.isDarkMode;
    return _buildCenteredStepForm(
      key: _step1Key,
      children: [
        Text(
          widget.isTaglish
              ? "Nagpadala kami ng 6-digit code sa iyong numero/email. (MOCK UI)"
              : "We've sent a 6-digit code to your contact. (MOCK UI)",
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 16, color: isDark ? Colors.white70 : Colors.black87),
        ),
        const SizedBox(height: 32),
        _buildTextField(
          controller: _otpCtrl,
          label: "6-Digit OTP",
          icon: Icons.security_rounded,
          isDark: isDark,
          inputType: TextInputType.number,
          maxLength: 6,
          textAlign: TextAlign.center,
          validator: (val) {
            if (val == null || val.length < 6)
              return "Enter complete 6-digit OTP";
            return null;
          },
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isOtpVerified ? null : _verifyOtp,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3784DF),
              foregroundColor: Colors.white,
              disabledBackgroundColor:
                  isDark ? Colors.white10 : Colors.grey[300],
              disabledForegroundColor:
                  isDark ? Colors.white54 : Colors.grey[500],
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: Text(
              _isOtpVerified
                  ? (widget.isTaglish ? "Na-verify na" : "Verified")
                  : (widget.isTaglish ? "I-verify" : "Verify"),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () {/* Resend OTP Logic */},
          child: Text(widget.isTaglish ? "I-resend ang Code" : "Resend Code",
              style: const TextStyle(
                  color: Color(0xFF3784DF),
                  fontWeight: FontWeight.bold,
                  fontSize: 17)),
        )
      ],
    );
  }

  Widget _buildStep2() {
    final isDark = widget.isDarkMode;
    return _buildCenteredStepForm(
      key: _step2Key,
      children: [
        _buildTextField(
          controller: _streetCtrl,
          label: "Street Address (e.g., 123 Rizal St.)",
          icon: Icons.home_rounded,
          isDark: isDark,
        ),
        const SizedBox(height: 24),
        _buildTextField(
          controller: _addressLine2Ctrl,
          label: "Address Line 2 (Optional: Unit, Floor)",
          icon: Icons.business_rounded,
          isDark: isDark,
          validator: (val) => null, // Optional
        ),
        const SizedBox(height: 24),
        _buildDropdownField(
          label: "Barangay (Marikina only)",
          icon: Icons.map_rounded,
          value: _selectedBarangay,
          items: [
            "Barangka",
            "Calumpang",
            "Concepcion Dos",
            "Concepcion Uno",
            "Fortune",
            "Industrial Valley",
            "Jesus De La Pena",
            "Malanday",
            "Marikina Heights",
            "Nangka",
            "Parang",
            "San Roque",
            "Santa Elena",
            "Santo Nino",
            "Tanong",
            "Tumana"
          ],
          isDark: isDark,
          onChanged: (val) => setState(() => _selectedBarangay = val),
        ),
      ],
    );
  }

  Widget _buildBottomControls() {
    final isDark = widget.isDarkMode;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A2B3C) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              offset: const Offset(0, -4),
              blurRadius: 16,
            )
          ]),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed:
                      (_currentStep == 1 && !_isOtpVerified) ? null : _nextStep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3784DF),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        isDark ? Colors.white10 : Colors.grey[300],
                    disabledForegroundColor:
                        isDark ? Colors.white54 : Colors.grey[500],
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: Text(
                    _currentStep == _totalSteps - 1
                        ? _t("signupBtn")
                        : (widget.isTaglish ? "Susunod" : "Next"),
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0),
                  ),
                ),
              ),
            ],
          ),
          if (_currentStep == 0)
            Padding(
              padding: const EdgeInsets.only(top: 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _t("alreadyAccount"),
                    style: TextStyle(
                        color: isDark ? Colors.white70 : Colors.black54,
                        fontSize: 15),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LoginScreen(
                            isTaglish: widget.isTaglish,
                            isDarkMode: widget.isDarkMode,
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      "Login",
                      style: TextStyle(
                          color: Color(0xFF3784DF),
                          fontWeight: FontWeight.bold,
                          fontSize: 15),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDark,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onTogglePassword,
    Function(String)? onChanged,
    TextInputType? inputType,
    int maxLines = 1,
    int? maxLength,
    String? prefixText,
    TextAlign textAlign = TextAlign.start,
    String? Function(String?)? validator,
  }) {
    final fillColor =
        isDark ? const Color(0xFF253B50) : const Color(0xFFF4F9FF);
    final iconColor =
        isDark ? Colors.white54 : const Color(0xFF3784DF).withOpacity(0.7);
    final defaultBorderColor = isDark ? Colors.white10 : Colors.transparent;

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: inputType,
      maxLines: maxLines,
      maxLength: maxLength,
      onChanged: onChanged,
      textAlign: textAlign,
      style: TextStyle(
          color: isDark ? Colors.white : Colors.black87, fontSize: 18),
      validator: validator ??
          (val) => (val == null || val.isEmpty) ? "Required" : null,
      decoration: InputDecoration(
        counterText: "",
        prefixText: prefixText,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        labelText: label,
        labelStyle: TextStyle(color: iconColor, fontSize: 15),
        prefixIcon: Icon(icon, color: iconColor),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  obscureText
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: iconColor,
                ),
                onPressed: onTogglePassword,
              )
            : null,
        filled: true,
        fillColor: fillColor,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: defaultBorderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFF3784DF), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required IconData icon,
    required String? value,
    required List<String> items,
    required bool isDark,
    required Function(String?) onChanged,
  }) {
    final fillColor =
        isDark ? const Color(0xFF253B50) : const Color(0xFFF4F9FF);
    final iconColor =
        isDark ? Colors.white54 : const Color(0xFF3784DF).withOpacity(0.7);
    final defaultBorderColor = isDark ? Colors.white10 : Colors.transparent;

    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: isDark ? const Color(0xFF1A2B3C) : Colors.white,
      style: TextStyle(
          color: isDark ? Colors.white : Colors.black87, fontSize: 18),
      validator: (val) => (val == null || val.isEmpty) ? "Required" : null,
      decoration: InputDecoration(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        labelText: label,
        labelStyle: TextStyle(color: iconColor, fontSize: 15),
        prefixIcon: Icon(icon, color: iconColor),
        filled: true,
        fillColor: fillColor,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: defaultBorderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFF3784DF), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      ),
      items:
          items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
    );
  }

  /// ---------- COMPACT AGREEMENT WITH POPUPS ----------
  Widget _buildCompactAgreement() {
    final isDark = widget.isDarkMode;
    final textColor = isDark ? Colors.white70 : Colors.black87;
    final linkColor = const Color(0xFF3784DF);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            value: _agreedToTerms,
            onChanged: (val) => setState(() => _agreedToTerms = val ?? false),
            activeColor: linkColor,
            side: BorderSide(
                color: isDark ? Colors.white54 : Colors.grey, width: 2),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(fontSize: 13, color: textColor, height: 1.5),
              children: [
                TextSpan(
                    text: widget.isTaglish
                        ? "Sumasang-ayon ako sa "
                        : "I agree to the "),
                TextSpan(
                  text: "Terms and Conditions",
                  style:
                      TextStyle(color: linkColor, fontWeight: FontWeight.bold),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () => _showLegalPopup(
                        "Terms and Conditions", _getTermsOfServiceContent()),
                ),
                TextSpan(text: widget.isTaglish ? " at " : " and "),
                TextSpan(
                  text: "Privacy Policy",
                  style:
                      TextStyle(color: linkColor, fontWeight: FontWeight.bold),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () => _showLegalPopup(
                        "Privacy Policy", _getPrivacyPolicyContent()),
                ),
                const TextSpan(text: "."),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showLegalPopup(String title, String content) {
    showDialog(
      context: context,
      builder: (context) {
        final isDark = widget.isDarkMode;
        final bgColor = isDark ? const Color(0xFF1A2B3C) : Colors.white;
        final textColor = isDark ? Colors.white : Colors.black87;

        return AlertDialog(
          backgroundColor: bgColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(title,
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child:
                Text(content, style: TextStyle(color: textColor, fontSize: 15)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(widget.isTaglish ? "Isara" : "Close",
                  style: const TextStyle(
                      color: Color(0xFF3784DF),
                      fontWeight: FontWeight.bold,
                      fontSize: 16)),
            ),
          ],
        );
      },
    );
  }

  /// ---------- CONTENT STRINGS ----------
  String _getTermsOfServiceContent() {
    return """FloodGuard AI Terms of Service

1. Acceptance of Terms
By accessing and using FloodGuard AI, you accept and agree to be bound by the terms and provision of this agreement.

2. Use License
Permission is granted to temporarily download one copy of the materials (information or software) on FloodGuard AI for personal, non-commercial transitory viewing only. This is the grant of a license, not a transfer of title, and under this license you may not:
- Modifying or copying the materials
- Using the materials for commercial purposes
- Attempting to decompile or reverse engineer any software contained on FloodGuard AI
- Removing any copyright or other proprietary notations from the materials
- Transferring the materials to another person or "mirroring" the materials on any other server

3. Disclaimer
The materials on FloodGuard AI are provided on an 'as is' basis. FloodGuard AI makes no warranties, expressed or implied, and hereby disclaims and negates all other warranties including, without limitation, implied warranties or conditions of merchantability, fitness for a particular purpose, or non-infringement of intellectual property or other violation of rights.

4. Limitations
In no event shall FloodGuard AI or its suppliers be liable for any damages (including, without limitation, damages for loss of data or profit, or due to business interruption) arising out of the use or inability to use the materials on FloodGuard AI.""";
  }

  String _getPrivacyPolicyContent() {
    return """FloodGuard AI Privacy Policy

1. Introduction
FloodGuard AI ("we" or "us" or "our") operates the FloodGuard AI application. This page informs you of our policies regarding the collection, use, and disclosure of personal data when you use our Service and the choices you have associated with that data.

2. Information Collection and Use
We collect several different types of information for various purposes to provide and improve our Service to you.

Types of Data Collected:
- Personal Data: While using our Service, we may ask you to provide us with certain personally identifiable information that can be used to contact or identify you ("Personal Data"). This may include, but is not limited to:
  * Email address
  * First name and last name
  * Username
  * Location data

3. Use of Data
FloodGuard AI uses the collected data for various purposes:
- To provide and maintain our Service
- To notify you about changes to our Service
- To provide customer care and support
- To gather analysis or valuable information so that we can improve our Service
- To monitor the usage of our Service
- To detect, prevent and address technical issues

4. Security of Data
The security of your data is important to us, but remember that no method of transmission over the Internet or method of electronic storage is 100% secure. While we strive to use commercially acceptable means to protect your Personal Data, we cannot guarantee its absolute security.

5. Changes to This Privacy Policy
We may update our Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page.""";
  }

  Widget _buildSuccessContent(bool isDark) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 800),
          curve: Curves.elasticOut,
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.greenAccent,
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    )
                  ],
                ),
                child: const Icon(Icons.check_rounded,
                    color: Colors.white, size: 48),
              ),
            );
          },
        ),
        const SizedBox(height: 32),
        Text(
          widget.isTaglish ? "Tagumpay!" : "Success!",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF1A2B3C),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          widget.isTaglish
              ? "Handa na ang iyong account."
              : "Your account has been created.",
          style: TextStyle(
            color: isDark ? Colors.white70 : Colors.grey[600],
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}

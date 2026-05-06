import 'login_dialog.dart';
import 'package:flutter/material.dart';
import '../data/translations.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/flood_api_service.dart';

class SignUpDialog extends StatefulWidget {
  final bool isTaglish;
  final bool isDarkMode;
  const SignUpDialog(
      {super.key, required this.isTaglish, required this.isDarkMode});

  @override
  State<SignUpDialog> createState() => _SignUpDialogState();
}

class _SignUpDialogState extends State<SignUpDialog> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _usernameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _confirmPasswordCtrl = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Terms & Privacy Policy agreement flags
  bool _agreedToTerms = false;
  bool _agreedToPrivacy = false;

  // Expandable state
  bool _termsExpanded = false;
  bool _privacyExpanded = false;

  bool _isSuccess = false;

  final ScrollController _termsScrollController = ScrollController();
  final ScrollController _privacyScrollController = ScrollController();
  bool _termsRead = false;
  bool _privacyRead = false;

  @override
  void initState() {
    super.initState();
    _termsScrollController.addListener(() {
      if (!mounted) return;
      if (!_termsRead &&
          _termsScrollController.hasClients &&
          _termsScrollController.offset >=
              _termsScrollController.position.maxScrollExtent - 20) {
        setState(() {
          _termsRead = true;
        });
      }
    });
    _privacyScrollController.addListener(() {
      if (!mounted) return;
      if (!_privacyRead &&
          _privacyScrollController.hasClients &&
          _privacyScrollController.offset >=
              _privacyScrollController.position.maxScrollExtent - 20) {
        setState(() {
          _privacyRead = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _termsScrollController.dispose();
    _privacyScrollController.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  bool _isStrongPassword(String password) {
    final regex = RegExp(
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&]).{8,}$',
    );
    return regex.hasMatch(password);
  }

  String _t(String key) {
    return Translations.texts[key]?[widget.isTaglish ? "tl" : "en"] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        transitionBuilder: (child, anim) =>
            ScaleTransition(scale: anim, child: child),
        child: _isSuccess ? _buildSuccessContent() : _buildFormContent(context),
      ),
    );
  }

  Widget _buildFormContent(BuildContext context) {
    final bgColor = widget.isDarkMode ? const Color(0xFF1A2B3C) : Colors.white;

    return Container(
      key: const ValueKey('form'),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 20,
            offset: Offset(0, 10),
          )
        ],
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// 🌊 LOGO
              Image.asset(
                'assets/flood_guard_icon-removebg.jpg',
                width: 84,
                height: 84,
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 12),

              /// TITLE
              Text(
                _t("createAccount"),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF3784DF),
                ),
              ),

              const SizedBox(height: 24),

              /// USERNAME
              TextFormField(
                controller: _usernameCtrl,
                style: TextStyle(
                    color: widget.isDarkMode ? Colors.white : Colors.black87),
                decoration: _inputDecoration(
                  label: _t("username"),
                  icon: Icons.person_outline,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Username is required";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              /// EMAIL
              TextFormField(
                controller: _emailCtrl,
                style: TextStyle(
                    color: widget.isDarkMode ? Colors.white : Colors.black87),
                keyboardType: TextInputType.emailAddress,
                decoration: _inputDecoration(
                  label: _t("email"),
                  icon: Icons.email_outlined,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Email is required";
                  }
                  final emailRegex =
                      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                  if (!emailRegex.hasMatch(value)) {
                    return "Enter a valid email (e.g. user@gmail.com)";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              /// MOBILE NUMBER
              TextFormField(
                controller: _phoneCtrl,
                style: TextStyle(
                    color: widget.isDarkMode ? Colors.white : Colors.black87),
                keyboardType: TextInputType.phone,
                decoration: _inputDecoration(
                  label: "Mobile Number",
                  icon: Icons.phone_android_rounded,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Mobile number is required";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              /// COMPLETE ADDRESS
              TextFormField(
                controller: _addressCtrl,
                style: TextStyle(
                    color: widget.isDarkMode ? Colors.white : Colors.black87),
                maxLines: 2,
                minLines: 1,
                decoration: _inputDecoration(
                  label:
                      widget.isTaglish ? "Buong Address" : "Complete Address",
                  icon: Icons.home_rounded,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Address is required";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              /// PASSWORD
              TextFormField(
                controller: _passwordCtrl,
                style: TextStyle(
                    color: widget.isDarkMode ? Colors.white : Colors.black87),
                obscureText: _obscurePassword,
                decoration: _passwordDecoration(
                  label: _t("password"),
                  obscure: _obscurePassword,
                  onToggle: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Password is required";
                  }
                  if (!_isStrongPassword(value)) {
                    return "Use 8+ chars with upper, lower, number & symbol";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              /// CONFIRM PASSWORD
              TextFormField(
                controller: _confirmPasswordCtrl,
                style: TextStyle(
                    color: widget.isDarkMode ? Colors.white : Colors.black87),
                obscureText: _obscureConfirmPassword,
                decoration: _passwordDecoration(
                  label: _t("confirmPassword"),
                  obscure: _obscureConfirmPassword,
                  onToggle: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                ),
                validator: (value) {
                  if (value != _passwordCtrl.text) {
                    return "Passwords do not match";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              /// TERMS & PRIVACY AGREEMENTS
              _buildAgreementSection(
                title: _t("agreeTerms"),
                content: _getTermsOfServiceContent(),
                isExpanded: _termsExpanded,
                isAgreed: _agreedToTerms,
                scrollController: _termsScrollController,
                isRead: _termsRead,
                onToggleExpand: () {
                  setState(() {
                    _termsExpanded = !_termsExpanded;
                  });
                },
                onToggleAgree: (value) {
                  setState(() {
                    _agreedToTerms = value ?? false;
                  });
                },
              ),

              const SizedBox(height: 12),

              _buildAgreementSection(
                title: _t("agreePrivacy"),
                content: _getPrivacyPolicyContent(),
                isExpanded: _privacyExpanded,
                isAgreed: _agreedToPrivacy,
                scrollController: _privacyScrollController,
                isRead: _privacyRead,
                onToggleExpand: () {
                  setState(() {
                    _privacyExpanded = !_privacyExpanded;
                  });
                },
                onToggleAgree: (value) {
                  setState(() {
                    _agreedToPrivacy = value ?? false;
                  });
                },
              ),

              const SizedBox(height: 24),

              /// TERMS
              Text(
                _t("terms"),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: widget.isDarkMode ? Colors.white70 : Colors.black54,
                ),
              ),

              const SizedBox(height: 24),

              /// SIGN UP BUTTON (enabled only if both agreements are checked)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: (_agreedToTerms && _agreedToPrivacy)
                        ? const Color(0xFF3784DF)
                        : Colors.grey[400],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: (_agreedToTerms && _agreedToPrivacy)
                      ? () async {
                          if (_formKey.currentState!.validate()) {
                            // Smart extraction: Check if address contains a known barangay
                            String finalBarangay = "Unknown";
                            final knownBarangays = [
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
                            ];
                            for (var b in knownBarangays) {
                              if (_addressCtrl.text
                                  .toLowerCase()
                                  .contains(b.toLowerCase())) {
                                finalBarangay = b;
                                break;
                              }
                            }

                            try {
                              // Call the new Firebase Auth Service
                              final userCredential = await AuthService().signUp(
                                _emailCtrl.text,
                                _passwordCtrl.text,
                                finalBarangay,
                              );

                              // Only proceed if signup was completely successful
                              if (userCredential != null &&
                                  userCredential.user != null) {
                                final newUser = userCredential.user!;
                                await FloodApiService.saveUserProfile(
                                  uid: newUser.uid,
                                  email: newUser.email!,
                                  firstName: _usernameCtrl.text.trim(),
                                  lastName: "",
                                  phone: _phoneCtrl.text.trim(),
                                  houseNo: "",
                                  streetName: _addressCtrl.text.trim(),
                                  barangay: finalBarangay,
                                  city: "Marikina City",
                                  province: "Metro Manila",
                                  zipCode: "1800",
                                  country: "Philippines",
                                );

                                setState(() {
                                  _isSuccess = true;
                                });
                                Future.delayed(const Duration(seconds: 2),
                                    () async {
                                  if (mounted) {
                                    await AuthService()
                                        .logout(); // Force manual login
                                    Navigator.pop(context);
                                    showDialog(
                                      context: context,
                                      builder: (_) => LoginDialog(
                                          isTaglish: widget.isTaglish,
                                          isDarkMode: widget.isDarkMode),
                                    );
                                  }
                                });
                              }
                            } catch (e) {
                              debugPrint("Signup interrupted: $e");
                              // Let the internal AuthService toast handle showing the error
                            }
                          }
                        }
                      : null,
                  child: Text(
                    _t("signupBtn"),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              /// BACK TO LOGIN
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (_) => LoginDialog(
                        isTaglish: widget.isTaglish,
                        isDarkMode: widget.isDarkMode),
                  );
                  // open login dialog again if needed
                },
                child: Text(
                  _t("alreadyAccount"),
                  style: const TextStyle(color: Color(0xFF3784DF)),
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessContent() {
    final bgColor = widget.isDarkMode ? const Color(0xFF1A2B3C) : Colors.white;

    return Container(
      key: const ValueKey('success'),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3784DF).withOpacity(0.2),
            blurRadius: 30,
            offset: const Offset(0, 15),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 800),
            curve: Curves.elasticOut,
            builder: (context, value, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  Transform.scale(
                    scale: value * 1.5,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50)
                            .withOpacity((0.1 * (1 - value)).clamp(0.0, 1.0)),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Transform.scale(
                    scale: value,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF66BB6A), Color(0xFF43A047)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x4D4CAF50),
                            blurRadius: 12,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 32),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutBack,
            builder: (context, value, child) {
              return Opacity(
                opacity: value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: Column(
              children: [
                Text(
                  widget.isTaglish ? "Tagumpay!" : "Welcome Aboard!",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: widget.isDarkMode
                        ? Colors.white
                        : const Color(0xFF1A2B3C),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.isTaglish
                      ? "Handa na ang iyong account."
                      : "Your account has been created successfully.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color:
                        widget.isDarkMode ? Colors.white70 : Colors.grey[600],
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3784DF)),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                widget.isTaglish
                    ? "Bumabalik sa login..."
                    : "Redirecting to login...",
                style: const TextStyle(
                  color: Color(0xFF3784DF),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// ---------- INPUT STYLES ----------
  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    final subTextColor = widget.isDarkMode ? Colors.white70 : Colors.black54;
    final inputFillColor = widget.isDarkMode ? const Color(0xFF253B50) : null;
    final borderColor = widget.isDarkMode ? Colors.white24 : Colors.grey;

    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: subTextColor),
      prefixIcon: Icon(icon, color: subTextColor),
      filled: widget.isDarkMode,
      fillColor: inputFillColor,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: borderColor),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  InputDecoration _passwordDecoration({
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    final subTextColor = widget.isDarkMode ? Colors.white70 : Colors.black54;
    final inputFillColor = widget.isDarkMode ? const Color(0xFF253B50) : null;
    final borderColor = widget.isDarkMode ? Colors.white24 : Colors.grey;

    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: subTextColor),
      prefixIcon: Icon(Icons.lock_outline, color: subTextColor),
      suffixIcon: IconButton(
        icon: Icon(
          obscure ? Icons.visibility_off : Icons.visibility,
          color: subTextColor,
        ),
        onPressed: onToggle,
      ),
      filled: widget.isDarkMode,
      fillColor: inputFillColor,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: borderColor),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  /// ---------- AGREEMENT SECTION BUILDER ----------
  Widget _buildAgreementSection({
    required String title,
    required String content,
    required bool isExpanded,
    required bool isAgreed,
    required VoidCallback onToggleExpand,
    required Function(bool?) onToggleAgree,
    required ScrollController scrollController,
    required bool isRead,
  }) {
    final borderColor = widget.isDarkMode ? Colors.white24 : Colors.grey[300]!;
    final textColor = widget.isDarkMode ? Colors.white : Colors.black87;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          // Header with checkbox and expand toggle
          GestureDetector(
            onTap: onToggleExpand,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Checkbox(
                    value: isAgreed,
                    onChanged: isRead ? onToggleAgree : null,
                    activeColor: const Color(0xFF3784DF),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: textColor,
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: const Color(0xFF3784DF),
                  ),
                ],
              ),
            ),
          ),
          // Expanded content
          if (isExpanded)
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: widget.isDarkMode
                    ? const Color(0xFF253B50)
                    : Colors.grey[50],
                border: Border(
                  top: BorderSide(color: borderColor),
                ),
              ),
              constraints: const BoxConstraints(maxHeight: 200),
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(12),
                child: Text(
                  content,
                  style: TextStyle(
                    fontSize: 12,
                    color:
                        widget.isDarkMode ? Colors.white70 : Colors.grey[700],
                    height: 1.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// ---------- TERMS & POLICY CONTENT ----------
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
}

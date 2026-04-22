import 'package:flutter/material.dart';
import 'signup_dialog.dart';
import '../data/translations.dart';
import '../services/auth_service.dart';

class LoginDialog extends StatefulWidget {
  final bool isTaglish;
  final bool isDarkMode;
  const LoginDialog(
      {super.key, required this.isTaglish, required this.isDarkMode});

  @override
  State<LoginDialog> createState() => _LoginDialogState();
}

class _LoginDialogState extends State<LoginDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  String _t(String key) {
    return Translations.texts[key]?[widget.isTaglish ? "tl" : "en"] ?? key;
  }

  void _handleLogin() async {
    if (_emailCtrl.text.isEmpty || _passwordCtrl.text.isEmpty) return;

    // Firebase expects an email for login
    final userCredential = await AuthService().login(
      _emailCtrl.text.trim(),
      _passwordCtrl.text,
    );

    if (userCredential != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.isTaglish
                ? "Matagumpay na naka-login!"
                : "Logged in successfully!"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Close dialog on success
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isTaglish
              ? "Maling email o password"
              : "Invalid email or password"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: _dialogContent(context),
    );
  }

  Widget _dialogContent(BuildContext context) {
    final bgColor = widget.isDarkMode ? const Color(0xFF1A2B3C) : Colors.white;
    final subTextColor = widget.isDarkMode ? Colors.white70 : Colors.black54;
    final inputFillColor = widget.isDarkMode ? const Color(0xFF253B50) : null;
    final inputTextColor = widget.isDarkMode ? Colors.white : Colors.black87;
    final borderColor = widget.isDarkMode ? Colors.white24 : Colors.grey;

    return Container(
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// 🌊 LOGO
            Image.asset(
              'assets/logo.png',
              width: 80,
              height: 80,
            ),
            const SizedBox(height: 12),

            /// TITLE
            const Text(
              "FloodGuard AI",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Color(0xFF3784DF),
              ),
            ),

            const SizedBox(height: 6),
            Text(
              _t("loginTitle"),
              style: TextStyle(
                fontSize: 14,
                color: subTextColor,
              ),
            ),

            const SizedBox(height: 28),

            /// EMAIL
            TextField(
              controller: _emailCtrl,
              style: TextStyle(color: inputTextColor),
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: _t("email"),
                labelStyle: TextStyle(color: subTextColor),
                prefixIcon: Icon(Icons.email_outlined, color: subTextColor),
                filled: widget.isDarkMode,
                fillColor: inputFillColor,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: borderColor),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// PASSWORD
            TextField(
              controller: _passwordCtrl,
              style: TextStyle(color: inputTextColor),
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: _t("password"),
                labelStyle: TextStyle(color: subTextColor),
                prefixIcon: Icon(Icons.lock_outline, color: subTextColor),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: subTextColor,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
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
              ),
            ),

            const SizedBox(height: 12),

            /// FORGOT PASSWORD
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  // TODO: forgot password
                },
                child: Text(
                  _t("forgotPassword"),
                  style: const TextStyle(
                    color: Color(0xFF3784DF),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            /// LOGIN BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3784DF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  _handleLogin();
                },
                child: Text(
                  _t("loginBtn"),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            /// SIGN UP BUTTON
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (_) => SignUpDialog(
                        isTaglish: widget.isTaglish,
                        isDarkMode: widget.isDarkMode),
                  );
                },
                child: Text(
                  _t("signupBtn"),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3784DF),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// TERMS & PRIVACY
            Text(
              _t("terms"),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: subTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

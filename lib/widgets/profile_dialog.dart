import 'package:flutter/material.dart';
import '../data/translations.dart';
import '../models/user_profile_model.dart';
import '../services/flood_api_service.dart';
import '../services/auth_service.dart';

class ProfileDialog extends StatefulWidget {
  final bool isTaglish;
  final bool isDarkMode;
  final VoidCallback onLogout;

  const ProfileDialog({
    super.key,
    required this.isTaglish,
    required this.isDarkMode,
    required this.onLogout,
  });

  @override
  State<ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends State<ProfileDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  UserProfile? _userProfile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scaleAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = AuthService().currentUser;
    if (user == null) return;

    final profile = await FloodApiService.getUserProfile(user.uid);
    if (mounted) {
      setState(() {
        _userProfile = profile;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _t(String key) {
    return Translations.texts[key]?[widget.isTaglish ? "tl" : "en"] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    final username = _userProfile?.email.split('@')[0] ??
        user?.email?.split('@')[0] ??
        "User";
    final email = user?.email ?? "";
    final barangay =
        _isLoading ? "Loading..." : (_userProfile?.barangay ?? "N/A");

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: widget.isDarkMode ? const Color(0xFF1A2B3C) : Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Avatar with pulse effect ring
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: const Color(0xFF3784DF).withOpacity(0.2),
                        width: 2),
                  ),
                  child: const CircleAvatar(
                    radius: 45,
                    backgroundColor: Color(0xFF3784DF),
                    child: Icon(Icons.person, size: 45, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 20),

                // Welcome Text
                Text(
                  "${widget.isTaglish ? 'Kamusta' : 'Welcome'}, $username!",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF3784DF),
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 8),

                // Email Pill
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: widget.isDarkMode
                        ? const Color(0xFF253B50)
                        : Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.email_outlined,
                          size: 14,
                          color: widget.isDarkMode
                              ? Colors.white70
                              : Colors.grey[600]),
                      const SizedBox(width: 6),
                      Text(
                        email,
                        style: TextStyle(
                          color: widget.isDarkMode
                              ? Colors.white70
                              : Colors.grey[700],
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Barangay Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF3784DF).withOpacity(0.1),
                        const Color(0xFF3784DF).withOpacity(0.05)
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: const Color(0xFF3784DF).withOpacity(0.2)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _t("barangay").toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF3784DF).withOpacity(0.7),
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.location_on,
                              color: Color(0xFF3784DF), size: 20),
                          const SizedBox(width: 6),
                          Text(
                            barangay,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: widget.isDarkMode
                                  ? Colors.white
                                  : const Color(0xFF1A2B3C),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Logout Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      // Pop the dialog FIRST to avoid context issues during navigation.
                      if (mounted) Navigator.pop(context);
                      // Then, perform the logout action.
                      await AuthService().logout();
                      widget.onLogout();
                    },
                    icon: const Icon(Icons.logout_rounded, size: 20),
                    label: Text(_t("logout")),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.isDarkMode
                          ? const Color(0xFF3E2723)
                          : const Color(0xFFFFEBEE),
                      foregroundColor: widget.isDarkMode
                          ? const Color(0xFFFF8A80)
                          : Colors.red[700],
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

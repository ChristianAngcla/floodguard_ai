import 'package:flutter/material.dart';
import '../data/translations.dart';
import '../services/auth_service.dart';
import '../services/flood_api_service.dart';
import '../models/user_profile_model.dart';
import 'login_screen.dart';
import '../widgets/wave_background.dart';

class ProfileScreen extends StatefulWidget {
  final bool isTaglish;
  final bool isDarkMode;
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.isTaglish,
    required this.isDarkMode,
    required this.onLogout,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfile? _userProfile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  String _t(String key) {
    return Translations.texts[key]?[widget.isTaglish ? "tl" : "en"] ?? key;
  }

  Future<void> _loadProfile() async {
    final user = AuthService().currentUser;
    if (user != null) {
      final profile = await FloodApiService.getUserProfile(user.uid);
      if (mounted) {
        setState(() {
          _userProfile = profile;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _handleLogout() async {
    await AuthService().logout();
    widget.onLogout();
    if (mounted) {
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
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    final isDark = widget.isDarkMode;
    final bgColor = isDark ? const Color(0xFF1A2B3C) : const Color(0xFFF5F7FA);
    final cardColor = isDark ? const Color(0xFF253B50) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A2B3C);
    final subTextColor = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        title: Text(
          _t("profile"),
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          WaveBackground(isDarkMode: isDark),
          _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF3784DF)))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Avatar
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: const Color(0xFF3784DF), width: 2),
                        ),
                        child: const CircleAvatar(
                          radius: 50,
                          backgroundColor: Color(0xFF3784DF),
                          child:
                              Icon(Icons.person, size: 60, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _userProfile != null &&
                                (_userProfile!.firstName.isNotEmpty ||
                                    _userProfile!.lastName.isNotEmpty)
                            ? '${_userProfile!.firstName} ${_userProfile!.lastName}'
                                .trim()
                            : user?.email?.split('@')[0] ?? "User",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.email ?? "",
                        style: TextStyle(fontSize: 14, color: subTextColor),
                      ),
                      const SizedBox(height: 32),

                      // User Data Card
                      Container(
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildProfileItem(Icons.email_outlined, _t("email"),
                                user?.email ?? "N/A", textColor, subTextColor),
                            Divider(
                                color:
                                    isDark ? Colors.white10 : Colors.grey[200],
                                height: 1),
                            _buildProfileItem(
                                Icons.location_on_outlined,
                                _t("barangay"),
                                _userProfile?.barangay ?? "N/A",
                                textColor,
                                subTextColor),
                            Divider(
                                color:
                                    isDark ? Colors.white10 : Colors.grey[200],
                                height: 1),
                            _buildProfileItem(
                                Icons.phone_android_rounded,
                                "Mobile Number",
                                _userProfile?.phone ?? "N/A",
                                textColor,
                                subTextColor),
                            Divider(
                                color:
                                    isDark ? Colors.white10 : Colors.grey[200],
                                height: 1),
                            _buildProfileItem(
                                Icons.home_rounded,
                                "Complete Address",
                                _userProfile?.address ?? "N/A",
                                textColor,
                                subTextColor),
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Logout Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          onPressed: _handleLogout,
                          icon: const Icon(Icons.logout_rounded),
                          label: Text(
                            _t("logout"),
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildProfileItem(IconData icon, String title, String value,
      Color textColor, Color subTextColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF3784DF), size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                      fontSize: 12,
                      color: subTextColor,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                      fontSize: 16,
                      color: textColor,
                      fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

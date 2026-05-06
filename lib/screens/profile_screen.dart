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
  bool _isEditing = false;

  final _formKey = GlobalKey<FormState>();

  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _houseNoCtrl = TextEditingController();
  final _streetNameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController(text: "Marikina City");
  final _provinceCtrl = TextEditingController(text: "Metro Manila");
  final _zipCodeCtrl = TextEditingController(text: "1800");
  final _countryCtrl = TextEditingController(text: "Philippines");

  String? _selectedBarangay;

  final List<String> _marikinaBarangays = [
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

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _houseNoCtrl.dispose();
    _streetNameCtrl.dispose();
    _cityCtrl.dispose();
    _provinceCtrl.dispose();
    _zipCodeCtrl.dispose();
    _countryCtrl.dispose();
    super.dispose();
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
          if (profile != null) {
            _firstNameCtrl.text = profile.firstName;
            _lastNameCtrl.text = profile.lastName;
            _phoneCtrl.text = profile.phone;
            _houseNoCtrl.text = profile.houseNo;
            _streetNameCtrl.text = profile.streetName;
            _cityCtrl.text =
                profile.city.isNotEmpty ? profile.city : "Marikina City";
            _provinceCtrl.text =
                profile.province.isNotEmpty ? profile.province : "Metro Manila";
            _zipCodeCtrl.text =
                profile.zipCode.isNotEmpty ? profile.zipCode : "1800";
            _countryCtrl.text =
                profile.country.isNotEmpty ? profile.country : "Philippines";

            if (_marikinaBarangays.contains(profile.barangay)) {
              _selectedBarangay = profile.barangay;
            } else {
              _selectedBarangay = "Nangka";
            }
          }
          _isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);
    final user = AuthService().currentUser;

    if (user != null && _userProfile != null) {
      final success = await FloodApiService.saveUserProfile(
        uid: user.uid,
        email: _userProfile!.email,
        firstName: _firstNameCtrl.text.trim(),
        lastName: _lastNameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        houseNo: _houseNoCtrl.text.trim(),
        streetName: _streetNameCtrl.text.trim(),
        barangay: _selectedBarangay ?? "Unknown",
        city: _cityCtrl.text.trim(),
        province: _provinceCtrl.text.trim(),
        zipCode: _zipCodeCtrl.text.trim(),
        country: _countryCtrl.text.trim(),
      );

      if (mounted) {
        if (success) {
          setState(() => _isEditing = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(widget.isTaglish
                    ? "Na-save ang profile!"
                    : "Profile updated successfully!"),
                backgroundColor: Colors.green),
          );
          _loadProfile();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(widget.isTaglish
                    ? "Nabigo ang pag-save."
                    : "Failed to update profile."),
                backgroundColor: Colors.red),
          );
          setState(() => _isLoading = false);
        }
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
        actions: [
          if (!_isLoading && _userProfile != null)
            IconButton(
              icon: Icon(_isEditing ? Icons.close_rounded : Icons.edit_rounded,
                  color: const Color(0xFF3784DF)),
              onPressed: () {
                setState(() {
                  if (_isEditing) {
                    _loadProfile(); // Revert changes
                  }
                  _isEditing = !_isEditing;
                });
              },
            )
        ],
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

                      // Form Fields
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    controller: _firstNameCtrl,
                                    label: widget.isTaglish
                                        ? "Pangalan"
                                        : "First Name",
                                    icon: Icons.person_outline,
                                    isDark: isDark,
                                    readOnly: !_isEditing,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildTextField(
                                    controller: _lastNameCtrl,
                                    label: widget.isTaglish
                                        ? "Apelyido"
                                        : "Last Name",
                                    icon: Icons.person_outline,
                                    isDark: isDark,
                                    readOnly: !_isEditing,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              controller: _phoneCtrl,
                              label: "Mobile Number",
                              icon: Icons.phone_outlined,
                              isDark: isDark,
                              readOnly: !_isEditing,
                            ),
                            const SizedBox(height: 32),
                            const Divider(),
                            const SizedBox(height: 16),
                            _buildTextField(
                              controller: _houseNoCtrl,
                              label: "House No.",
                              icon: Icons.numbers_rounded,
                              isDark: isDark,
                              readOnly: !_isEditing,
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              controller: _streetNameCtrl,
                              label: "Street Name",
                              icon: Icons.add_road_rounded,
                              isDark: isDark,
                              readOnly: !_isEditing,
                            ),
                            const SizedBox(height: 16),
                            _buildDropdownField(
                              label: "Barangay",
                              icon: Icons.map_rounded,
                              value: _selectedBarangay,
                              items: _marikinaBarangays,
                              isDark: isDark,
                              readOnly: !_isEditing,
                              onChanged: _isEditing
                                  ? (val) =>
                                      setState(() => _selectedBarangay = val)
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    controller: _cityCtrl,
                                    label: "City",
                                    icon: Icons.location_city_rounded,
                                    isDark: isDark,
                                    readOnly: true,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildTextField(
                                    controller: _provinceCtrl,
                                    label: "Province",
                                    icon: Icons.map_outlined,
                                    isDark: isDark,
                                    readOnly: true,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    controller: _zipCodeCtrl,
                                    label: "ZIP Code",
                                    icon: Icons.markunread_mailbox_outlined,
                                    isDark: isDark,
                                    readOnly: true,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildTextField(
                                    controller: _countryCtrl,
                                    label: "Country",
                                    icon: Icons.public_rounded,
                                    isDark: isDark,
                                    readOnly: true,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),

                      if (_isEditing)
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3784DF),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            onPressed: _saveProfile,
                            icon: const Icon(Icons.save_rounded),
                            label: Text(
                              widget.isTaglish
                                  ? "I-save ang Profile"
                                  : "Save Profile",
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),

                      if (_isEditing) const SizedBox(height: 16),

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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDark,
    bool readOnly = false,
  }) {
    final fillColor =
        isDark ? const Color(0xFF253B50) : const Color(0xFFF4F9FF);
    final activeFillColor =
        readOnly ? (isDark ? Colors.black12 : Colors.grey[200]) : fillColor;
    final iconColor =
        isDark ? Colors.white54 : const Color(0xFF3784DF).withOpacity(0.7);
    final defaultBorderColor = isDark ? Colors.white10 : Colors.transparent;

    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      style: TextStyle(
          color: isDark ? Colors.white : Colors.black87, fontSize: 15),
      validator: (val) => (val == null || val.isEmpty) ? "Required" : null,
      decoration: InputDecoration(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelText: label,
        labelStyle: TextStyle(color: iconColor, fontSize: 14),
        prefixIcon: Icon(icon, color: iconColor),
        filled: true,
        fillColor: activeFillColor,
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: defaultBorderColor)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Color(0xFF3784DF), width: 2)),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required IconData icon,
    required String? value,
    required List<String> items,
    required bool isDark,
    bool readOnly = false,
    Function(String?)? onChanged,
  }) {
    final fillColor =
        isDark ? const Color(0xFF253B50) : const Color(0xFFF4F9FF);
    final activeFillColor =
        readOnly ? (isDark ? Colors.black12 : Colors.grey[200]) : fillColor;
    final iconColor =
        isDark ? Colors.white54 : const Color(0xFF3784DF).withOpacity(0.7);
    final defaultBorderColor = isDark ? Colors.white10 : Colors.transparent;

    return DropdownButtonFormField<String>(
      value: value,
      icon: readOnly
          ? const SizedBox()
          : null, // Hide dropdown arrow if read-only
      dropdownColor: isDark ? const Color(0xFF1A2B3C) : Colors.white,
      style: TextStyle(
          color: isDark ? Colors.white : Colors.black87, fontSize: 15),
      decoration: InputDecoration(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelText: label,
        labelStyle: TextStyle(color: iconColor, fontSize: 14),
        prefixIcon: Icon(icon, color: iconColor),
        filled: true,
        fillColor: activeFillColor,
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: defaultBorderColor)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Color(0xFF3784DF), width: 2)),
      ),
      items:
          items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
    );
  }
}

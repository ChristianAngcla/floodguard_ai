import 'package:flutter/material.dart';
import '../data/translations.dart';
import '../services/auth_service.dart';
import '../services/flood_api_service.dart';

class ReportFloodSheet extends StatefulWidget {
  final bool isTaglish;
  final bool isDarkMode;
  final VoidCallback onSuccess;
  final VoidCallback onSafe;
  final VoidCallback onUnsafe;

  const ReportFloodSheet({
    super.key,
    required this.isTaglish,
    required this.isDarkMode,
    required this.onSuccess,
    required this.onSafe,
    required this.onUnsafe,
  });

  @override
  State<ReportFloodSheet> createState() => _ReportFloodSheetState();
}

class _ReportFloodSheetState extends State<ReportFloodSheet> {
  bool _isLoading = true;
  String _currentLocation = "";
  double _floodRisk = 0.0;
  double _rainfall = 0.0;
  double _waterLevel = 0.0;
  double _maxWaterLevel = 0.0;
  double _montalbanWaterLevel = 0.0;
  double _sanMateoWaterLevel = 0.0;

  int _questionStep = 0; // 0: Flooding?, 1: Height?, 2: Safe?
  String? _selectedFloodHeight;
  bool _buttonsLocked = false;
  bool _isRaining = false; // To track if it's raining

  @override
  void initState() {
    super.initState();
    _loadRealData();
  }

  Future<void> _loadRealData() async {
    final user = AuthService().currentUser;
    String barangayName = "Nangka"; // Default fallback

    // If user is logged in, fetch their actual barangay from your backend
    if (user != null) {
      final userProfile = await FloodApiService.getUserProfile(user.uid);
      if (userProfile != null) {
        barangayName = userProfile.barangay;
      }
    }

    final data = await FloodApiService.getBarangayFloodData(barangayName);

    if (mounted) {
      setState(() {
        _currentLocation = "$barangayName, Marikina City";
        if (data != null) {
          _floodRisk = data.riskLevel.toDouble();
          _rainfall = data.rainfall;
          _waterLevel = data.waterLevel;
          _maxWaterLevel = data.maxWaterLevel;
          _montalbanWaterLevel = 0.0;
          _sanMateoWaterLevel = 0.0;
        }
        _isLoading = false;
      });
    }
  }

  /// 🚀 Handles the final submission to the backend API
  void _handleSubmitReport({required bool isSafe}) async {
    final user = AuthService().currentUser;
    if (user == null) {
      // This should be handled before showing the sheet, but as a fallback:
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_t("loginToReport")),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    // The location is the user's barangay.
    // We can add more detail from the user's report.
    String reportLocation = _currentLocation;
    if (_selectedFloodHeight != null) {
      reportLocation += " (Flood height: $_selectedFloodHeight)";
    }

    final success = await FloodApiService.submitFloodReport(
      location: reportLocation,
      isRaining: _isRaining,
      isSafe: isSafe,
      uid: user.uid,
    );

    if (mounted) {
      Navigator.pop(context); // Close the sheet
      if (success) {
        // Use the existing callbacks to show the right message
        widget.onSuccess(); // Shows "Report submitted"
        if (isSafe) {
          widget.onSafe(); // Shows "Glad you're safe..."
        } else {
          widget.onUnsafe(); // Shows preparedness guide
        }
      } else {
        // Show a generic error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.isTaglish
                ? "Nabigo ang pag-report."
                : "Failed to submit report."),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _t(String key) {
    return Translations.texts[key]?[widget.isTaglish ? "tl" : "en"] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = widget.isDarkMode;
    final subTextColor = isDarkMode ? Colors.white70 : Colors.grey[600];
    final dividerColor = isDarkMode ? Colors.grey[600] : Colors.grey[300];

    if (_isLoading) {
      return Container(
        padding: const EdgeInsets.all(40),
        height: 300,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(),
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Branding
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/logo.png',
                  width: 28,
                  height: 28,
                ),
                const SizedBox(width: 8),
                const Text(
                  "FloodGuard AI",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF3784DF),
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Description
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                _t("enterLocation"),
                key: ValueKey<String>(_t("enterLocation")),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: subTextColor,
                  height: 1.4,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Search Bar with Location
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[200]!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on_rounded,
                      color: Color(0xFF3784DF), size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _currentLocation,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Icon(Icons.search_rounded, size: 20, color: Colors.grey[400]),
                  const SizedBox(width: 8),
                  Icon(Icons.close_rounded, size: 20, color: Colors.grey[400]),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Possibility of Flooding Section
            _buildFloodingSection(),

            const SizedBox(height: 20),

            // Ilan MM (Rainfall) Section
            _buildRainfallSection(),

            const SizedBox(height: 20),

            // Water Level Section
            _buildDualMetricCard(
              label1: widget.isTaglish
                  ? "Antas ng Tubig (Marikina)"
                  : "Marikina Water Level",
              value1: _waterLevel,
              label2: _t("elevation"),
              value2: _maxWaterLevel,
            ),

            const SizedBox(height: 20),

            _buildDualMetricCard(
              label1: "Montalban Water Level",
              value1: _montalbanWaterLevel,
              label2: "San Mateo Water Level",
              value2: _sanMateoWaterLevel,
            ),

            const SizedBox(height: 32),

            // Rain Question
            _buildRainingSwitch(),

            const SizedBox(height: 24),

            // Question Text
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                _getQuestionText(),
                key: ValueKey<int>(_questionStep),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: isDarkMode ? Colors.white : const Color(0xFF1A2B3C),
                  letterSpacing: 0.5,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Safety Buttons
            _buildActionButtons(context),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildRainingSwitch() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: widget.isDarkMode ? const Color(0xFF253B50) : Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _t("didItRain"),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: widget.isDarkMode ? Colors.white70 : Colors.black87,
            ),
          ),
          Switch(
            value: _isRaining,
            onChanged: (value) {
              setState(() {
                _isRaining = value;
              });
            },
            activeColor: const Color(0xFF3784DF),
            trackColor: MaterialStateProperty.all(Colors.grey),
          ),
        ],
      ),
    );
  }

  String _getQuestionText() {
    if (_questionStep == 0) {
      return widget.isTaglish ? "Bumabaha ba?" : "Is it flooding?";
    } else if (_questionStep == 1) {
      return widget.isTaglish
          ? "Gaano kataas ang baha?"
          : "How high is the flood?";
    } else {
      return widget.isTaglish ? "Ligtas ka ba?" : "Are you safe?";
    }
  }

  Widget _buildActionButtons(BuildContext context) {
    if (_questionStep == 1) {
      // Height selection
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        children: [
          _buildHeightButton("Ankle", "Bukung-bukong"),
          _buildHeightButton("Knee", "Tuhod"),
          _buildHeightButton("Waist", "Bewang"),
          _buildHeightButton("Neck", "Leeg"),
          _buildHeightButton("Head", "Lampas tao"),
        ],
      );
    }

    // Yes/No buttons
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // No Button
        _buildSafetyButton(
          icon: Icons.close_rounded,
          color: const Color(0xFFFF5252),
          onTap: () {
            if (_buttonsLocked) return;
            if (_questionStep == 0) {
              // No flooding -> Check safety
              setState(() {
                _questionStep = 2;
                _buttonsLocked = true;
              });
              _unlockButtons();
            } else if (_questionStep == 2) {
              // Not safe -> Emergency
              _handleSubmitReport(isSafe: false);
            }
          },
        ),
        const SizedBox(width: 32),
        // Yes Button
        _buildSafetyButton(
          icon: Icons.check_rounded,
          color: const Color(0xFF4CAF50),
          onTap: () {
            if (_buttonsLocked) return;
            if (_questionStep == 0) {
              // Yes flooding -> Ask height
              setState(() {
                _questionStep = 1;
                _buttonsLocked = true;
              });
              _unlockButtons();
            } else if (_questionStep == 2) {
              // Safe -> Glad
              _handleSubmitReport(isSafe: true);
            }
          },
        ),
      ],
    );
  }

  Widget _buildHeightButton(String en, String tl) {
    final label = widget.isTaglish ? tl : en;
    final isSelected = _selectedFloodHeight == label;
    final color = const Color(0xFF3784DF);

    return InkWell(
      onTap: () {
        setState(() {
          _selectedFloodHeight = label;
          _questionStep = 2; // Go to safety check
          _buttonsLocked = true;
        });
        _unlockButtons();
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? color
              : (widget.isDarkMode ? Colors.white10 : Colors.grey[100]),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: isSelected ? color : Colors.grey.withOpacity(0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? Colors.white
                : (widget.isDarkMode ? Colors.white : Colors.black87),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _unlockButtons() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _buttonsLocked = false;
        });
      }
    });
  }

  Widget _buildFloodingSection() {
    return _buildAnimatedMetricCard(
      title: _t("floodChance"),
      value: _floodRisk,
      unit: "%",
      color: _getFloodColor(_floodRisk),
      maxValue: 100,
    );
  }

  Widget _buildRainfallSection() {
    return _buildAnimatedMetricCard(
      title: _t("rainfallLabel"),
      value: _rainfall,
      unit: " MM",
      color: const Color(0xFF5A6EC9),
      maxValue: 100,
    );
  }

  Widget _buildDualMetricCard({
    required String label1,
    required double value1,
    required String label2,
    required double value2,
  }) {
    final cardColor =
        widget.isDarkMode ? const Color(0xFF253B50) : Colors.white;
    final textColor = widget.isDarkMode ? Colors.white : Colors.black87;
    final subTextColor = widget.isDarkMode ? Colors.white70 : Colors.grey[600];
    final borderColor =
        widget.isDarkMode ? Colors.white10 : Colors.grey.withOpacity(0.15);
    final dividerColor =
        widget.isDarkMode ? Colors.grey[700] : Colors.grey[200];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        ...previousChildren,
                        if (currentChild != null) currentChild,
                      ],
                    );
                  },
                  child: Text(
                    label1,
                    key: ValueKey<String>(label1),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: subTextColor,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: value1),
                  duration: const Duration(milliseconds: 1500),
                  curve: Curves.easeOutExpo,
                  builder: (context, val, _) {
                    return Text(
                      "${val.toStringAsFixed(1)} M",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: dividerColor,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        ...previousChildren,
                        if (currentChild != null) currentChild,
                      ],
                    );
                  },
                  child: Text(
                    label2,
                    key: ValueKey<String>(label2),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: subTextColor,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: value2),
                  duration: const Duration(milliseconds: 1500),
                  curve: Curves.easeOutExpo,
                  builder: (context, val, _) {
                    return Text(
                      "${val.toStringAsFixed(1)} M",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedMetricCard({
    required String title,
    required double value,
    required String unit,
    required Color color,
    required double maxValue,
  }) {
    final cardColor =
        widget.isDarkMode ? const Color(0xFF253B50) : Colors.white;
    final textColor = widget.isDarkMode ? Colors.white : Colors.black87;
    final subTextColor = widget.isDarkMode ? Colors.white70 : Colors.grey[600];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: widget.isDarkMode
                ? Colors.white10
                : Colors.grey.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                alignment: Alignment.centerLeft,
                children: [
                  ...previousChildren,
                  if (currentChild != null) currentChild,
                ],
              );
            },
            child: Text(
              title,
              key: ValueKey<String>(title),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: subTextColor,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: value),
                duration: const Duration(milliseconds: 1500),
                curve: Curves.easeOutExpo,
                builder: (context, val, _) {
                  return Text(
                    "${val.toInt()}$unit",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                      letterSpacing: -1,
                    ),
                  );
                },
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: value / maxValue),
                      duration: const Duration(milliseconds: 1500),
                      curve: Curves.easeOutExpo,
                      builder: (context, val, _) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: val,
                            minHeight: 10,
                            backgroundColor: Colors.grey[100],
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: widget.isDarkMode ? const Color(0xFF253B50) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.1), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          splashColor: color.withOpacity(0.1),
          highlightColor: color.withOpacity(0.05),
          child: Icon(
            icon,
            size: 36,
            color: color,
          ),
        ),
      ),
    );
  }

  Color _getFloodColor(double percentage) {
    if (percentage < 30) return const Color(0xFFA8E6A3); // Green
    if (percentage < 50) return const Color(0xFFFFE08A); // Yellow
    if (percentage < 70) return const Color(0xFFFFB066); // Orange
    return const Color(0xFFEF5350); // Red
  }
}

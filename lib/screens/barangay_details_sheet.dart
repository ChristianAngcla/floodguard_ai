import 'package:flutter/material.dart';

class BarangayDetailsSheet extends StatelessWidget {
  final String barangayName;
  final int riskLevel;
  final double rainfall;
  final double waterLevel;
  final double maxWaterLevel;
  final double montalbanWaterLevel;
  final double sanMateoWaterLevel;
  final bool isTaglish;
  final bool isDarkMode;

  const BarangayDetailsSheet({
    super.key,
    required this.barangayName,
    required this.riskLevel,
    required this.rainfall,
    required this.waterLevel,
    required this.maxWaterLevel,
    this.montalbanWaterLevel = 0.0,
    this.sanMateoWaterLevel = 0.0,
    required this.isTaglish,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    // Determine status based on risk
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final subTextColor = isDarkMode ? Colors.white70 : Colors.grey[600];
    final cardColor = isDarkMode ? const Color(0xFF253B50) : Colors.white;
    final borderColor =
        isDarkMode ? Colors.white10 : Colors.grey.withOpacity(0.15);
    final dividerColor = isDarkMode ? Colors.grey[600] : Colors.grey[300];
    final backgroundColor = isDarkMode ? const Color(0xFF1A2B3C) : Colors.white;

    String statusTitle;
    String statusDesc;
    Color statusColor;
    IconData statusIcon;

    if (riskLevel < 30) {
      statusTitle = isTaglish ? "Ligtas" : "Low Risk";
      statusDesc =
          isTaglish ? "Normal ang kondisyon." : "Conditions are normal.";
      statusColor = const Color(0xFF4CAF50);
      statusIcon = Icons.check_circle_rounded;
    } else if (riskLevel < 70) {
      statusTitle = isTaglish ? "Mag-ingat" : "Moderate Risk";
      statusDesc =
          isTaglish ? "Maging alerto sa pagbabago." : "Stay alert for updates.";
      statusColor = const Color(0xFFFF9800);
      statusIcon = Icons.warning_rounded;
    } else {
      statusTitle = isTaglish ? "Mapanganib" : "High Risk";
      statusDesc =
          isTaglish ? "Maghanda sa paglikas." : "Prepare for evacuation.";
      statusColor = const Color(0xFFE53935);
      statusIcon = Icons.error_rounded;
    }

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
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

              // Header
              Text(
                barangayName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3784DF),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isTaglish
                    ? "Kasalukuyang lagay ng panahon at baha"
                    : "Current weather and flood status",
                style: TextStyle(
                  fontSize: 14,
                  color: subTextColor,
                ),
              ),

              const SizedBox(height: 20),

              // Status Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(isDarkMode ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: statusColor.withOpacity(isDarkMode ? 0.5 : 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(statusIcon, color: statusColor, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            statusTitle,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                          Text(
                            statusDesc,
                            style: TextStyle(
                              fontSize: 13,
                              color: statusColor.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Metrics
              _buildAnimatedMetricCard(
                title: isTaglish ? "Posibilidad ng Baha" : "Flood Chance",
                value: riskLevel.toDouble(),
                unit: "%",
                color: _getFloodColor(riskLevel.toDouble()),
                maxValue: 100,
              ),
              const SizedBox(height: 16),
              _buildAnimatedMetricCard(
                title: isTaglish ? "Dami ng Ulan" : "Rainfall",
                value: rainfall,
                unit: " mm",
                color: const Color(0xFF5A6EC9),
                maxValue: 150,
              ),
              const SizedBox(height: 16),

              // Water Level Row
              _buildDualMetricCard(
                label1: isTaglish
                    ? "Antas ng Tubig (Marikina)"
                    : "Marikina Water Level",
                value1: "${waterLevel.toStringAsFixed(1)} M",
                label2: isTaglish ? "Elevasyon" : "Elevation",
                value2: "${maxWaterLevel.toStringAsFixed(1)} M",
              ),

              const SizedBox(height: 16),

              // Montalban & San Mateo Water Levels
              _buildDualMetricCard(
                label1: "Montalban Water Level",
                value1: "${montalbanWaterLevel.toStringAsFixed(1)} M",
                label2: "San Mateo Water Level",
                value2: "${sanMateoWaterLevel.toStringAsFixed(1)} M",
              ),

              const SizedBox(height: 24),

              // Recommendations
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  isTaglish ? "Mga Rekomendasyon" : "Recommendations",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildRecommendationItem(
                Icons.radio_rounded,
                isTaglish
                    ? "Makinig sa radyo para sa balita."
                    : "Monitor local news for updates.",
              ),
              _buildRecommendationItem(
                Icons.medical_services_outlined,
                isTaglish
                    ? "Ihanda ang emergency kit."
                    : "Prepare your emergency kit.",
              ),
              if (riskLevel > 50)
                _buildRecommendationItem(
                  Icons.battery_charging_full_rounded,
                  isTaglish
                      ? "I-charge ang mga cellphone."
                      : "Keep devices fully charged.",
                ),

              const SizedBox(height: 24),

              // Close Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isDarkMode ? const Color(0xFF253B50) : Colors.grey[200],
                    foregroundColor: textColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    isTaglish ? "Isara" : "Close",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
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

  Widget _buildAnimatedMetricCard({
    required String title,
    required double value,
    required String unit,
    required Color color,
    required double maxValue,
  }) {
    final cardColor = isDarkMode ? const Color(0xFF253B50) : Colors.white;
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final subTextColor = isDarkMode ? Colors.white70 : Colors.grey[600];
    final borderColor =
        isDarkMode ? Colors.white10 : Colors.grey.withOpacity(0.15);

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: subTextColor,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: value),
                duration: const Duration(milliseconds: 1000),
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
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (value / maxValue).clamp(0.0, 1.0),
                    minHeight: 10,
                    backgroundColor: Colors.grey[100],
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDualMetricCard({
    required String label1,
    required String value1,
    required String label2,
    required String value2,
  }) {
    final cardColor = isDarkMode ? const Color(0xFF253B50) : Colors.white;
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final subTextColor = isDarkMode ? Colors.white70 : Colors.grey[600];
    final borderColor =
        isDarkMode ? Colors.white10 : Colors.grey.withOpacity(0.15);
    final dividerColor = isDarkMode ? Colors.grey[700] : Colors.grey[200];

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
                Text(
                  label1,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: subTextColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  value1,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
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
                Text(
                  label2,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: subTextColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  value2,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationItem(IconData icon, String text) {
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final iconBgColor = isDarkMode ? Colors.white10 : Colors.grey[100];
    final iconColor = isDarkMode ? Colors.white70 : Colors.grey[700];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14, color: textColor),
            ),
          ),
        ],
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

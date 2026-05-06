import 'package:flutter/material.dart';

class WelcomePopup extends StatelessWidget {
  final bool isTaglish;
  final VoidCallback onOpenFloodMap;
  final String? warningTitle;
  final String? warningBody;

  const WelcomePopup({
    super.key,
    required this.isTaglish,
    required this.onOpenFloodMap,
    this.warningTitle,
    this.warningBody,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Logo with background
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF3784DF).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/new_logo.jpg',
                width: 64,
                height: 64,
                fit: BoxFit.contain,
              ),
            ),

            const SizedBox(height: 24),

            Text(
              isTaglish ? "Maligayang Pagdating!" : "Welcome to FloodGuard AI",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF3784DF),
                letterSpacing: -0.5,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              isTaglish
                  ? "Ang sistema ay nagpo-forecast at nagvi-visualize ng flood hazards sa Marikina City gamit ang machine learning batay sa elevation, Water level, ulan, at historical flood data. Ipinapakita ito bilang color-coded risk map (Safe, Warning, Critical) para suportahan ang preparedness at mitigation."
                  : "The system forecasts and visualizes flood hazards in Marikina City by using machine learning to assess probabilities based on elevation, Water Level, rainfall, and historical flood data. It displays a color-coded risk map (Safe, Warning, Critical) that supports the preparedness and mitigation phases of disaster management.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),

            const SizedBox(height: 24),

            // Warning Section
            if (warningTitle != null && warningBody != null)
              Container(
                margin: const EdgeInsets.only(bottom: 24),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0), // Light orange
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFCC80)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            color: Colors.orange, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            warningTitle!,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      warningBody!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange[900],
                      ),
                    ),
                  ],
                ),
              ),

            // Legend Section
            Container(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                children: [
                  Text(
                    isTaglish ? "Antas ng Baha" : "Flood Levels",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildLegendItem(
                          const Color(0xFFD32F2F),
                          isTaglish
                              ? "3rd Alarm (FORCE EVACUATION): ≥ 18m"
                              : "3rd ALARM (FORCE EVACUATION): ≥ 18m"),
                      _buildLegendItem(
                          const Color(0xFFFF9800),
                          isTaglish
                              ? "2nd Alarm (PREPARE TO EVACUATE): ≥ 16m"
                              : "2nd ALARM (PREPARE TO EVACUATE): ≥ 16m"),
                      _buildLegendItem(
                          const Color(0xFFFBC02D),
                          isTaglish
                              ? "1st Alarm (ALERT): ≥ 15m"
                              : "1st ALARM (ALERT): ≥ 15m"),
                      _buildLegendItem(
                          const Color(0xFF4CAF50),
                          isTaglish
                              ? "Normal (SAFE): < 15m"
                              : "NORMAL (SAFE): < 15m"),
                    ],
                  ),
                ],
              ),
            ),

            // 🗺️ FLOOD MAP
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onOpenFloodMap,
                icon: const Icon(Icons.map_outlined),
                label: Text(
                  isTaglish ? "Tingnan ang Flood Map" : "View Flood Map",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF3784DF),
                  side: const BorderSide(color: Color(0xFF3784DF)),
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
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black87),
        ),
      ],
    );
  }
}

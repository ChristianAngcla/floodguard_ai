import 'package:flutter/material.dart';

class FloodLegendCard extends StatelessWidget {
  final bool isDarkMode;
  final bool isTaglish;
  final bool isExpanded;
  final VoidCallback onToggle;

  const FloodLegendCard({
    super.key,
    required this.isDarkMode,
    required this.isTaglish,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          constraints: BoxConstraints(
            minWidth: isExpanded ? 300 : 140,
          ),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDarkMode
                ? const Color(0xFF2C3E50)
                : Colors.white.withOpacity(0.95),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: isExpanded ? _buildExpanded() : _buildCollapsed(),
        ),
      ),
    );
  }

  Widget _buildCollapsed() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.water, color: Colors.blue),
        const SizedBox(width: 8),
        Text(
          isTaglish ? "Antas ng Baha" : "Flood Level",
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.blueAccent,
          ),
        ),
      ],
    );
  }

  Widget _buildExpanded() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isTaglish ? "Antas ng Baha" : "Flood Levels",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        // Four-category legend matching new metrics
        _legendRow(
            const Color(0xFFD32F2F),
            isTaglish
                ? "3rd Alarm (FORCE EVACUATION): ≥ 18m"
                : "3rd ALARM (FORCE EVACUATION): ≥ 18m"),
        _legendRow(
            const Color(0xFFFF9800),
            isTaglish
                ? "2nd Alarm (PREPARE TO EVACUATE): ≥ 16m"
                : "2nd ALARM (PREPARE TO EVACUATE): ≥ 16m"),
        _legendRow(
            const Color(0xFFFBC02D),
            isTaglish
                ? "1st Alarm (ALERT): ≥ 15m"
                : "1st ALARM (ALERT): ≥ 15m"),
        _legendRow(const Color(0xFF4CAF50),
            isTaglish ? "Normal (SAFE): < 15m" : "NORMAL (SAFE): < 15m"),
      ],
    );
  }

  Widget _legendRow(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: isDarkMode ? Colors.white70 : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

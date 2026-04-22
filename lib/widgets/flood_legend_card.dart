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
            minWidth: isExpanded ? 200 : 140,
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
        // Three-category legend: Safe, Warning, Critical
        _legendRow(
            const Color(0xFF4CAF50), isTaglish ? "Ligtas" : "Safe Level"),
        _legendRow(const Color(0xFFFFC107), isTaglish ? "Babala" : "Warning"),
        _legendRow(
            const Color(0xFFE53935), isTaglish ? "Kritikal" : "Critical"),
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

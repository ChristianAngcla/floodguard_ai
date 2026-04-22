import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../models/flood_segment.dart';

class MarikinaFloodLayer extends StatelessWidget {
  final bool isVisible;
  final List<FloodSegment> floods;

  const MarikinaFloodLayer({
    super.key,
    required this.isVisible,
    required this.floods,
  });

  Color _floodColor(String level) {
    // Five-category palette
    const ankle = Color(0xFFA8E6A3); // light green
    const knee = Color(0xFF53B175); // slightly darker green
    const waist = Color(0xFFFFE08A); // yellow
    const shoulder = Color(0xFFFFB066); // orange
    const overhead = Color(0xFFEF5350); // red

    final key = level.toLowerCase();

    // Direct mapping for five-category names
    switch (key) {
      case 'ankle':
        return ankle;
      case 'knee':
        return knee;
      case 'waist':
        return waist;
      case 'shoulder':
        return shoulder;
      case 'overhead':
        return overhead;
      // Backwards compatibility for existing three-level data
      case 'high':
        return overhead;
      case 'medium':
        return waist;
      case 'low':
      default:
        return ankle;
    }
  }

  double _floodWidth(String level) {
    final key = level.toLowerCase();

    switch (key) {
      case 'overhead':
        return 12;
      case 'shoulder':
        return 10;
      case 'waist':
        return 8;
      case 'knee':
        return 7;
      case 'ankle':
      default:
        // low/medium/high fallback handled elsewhere; keep smaller width
        return 6;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();

    return Stack(
      children: [
        // 🌊 Flood polylines
        PolylineLayer(
          polylines: floods.map((flood) {
            return Polyline(
              points: flood.points,
              strokeWidth: _floodWidth(flood.level),
              color: _floodColor(flood.level).withOpacity(0.85),
            );
          }).toList(),
        ),

        // ⚠️ Flood markers
        MarkerLayer(
          markers: floods.map((flood) {
            final midPoint = flood.points[flood.points.length ~/ 2];

            return Marker(
              point: midPoint,
              width: 40,
              height: 40,
              child: Icon(
                Icons.warning_amber_rounded,
                size: 36,
                color: _floodColor(flood.level),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

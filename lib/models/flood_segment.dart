import 'package:latlong2/latlong.dart';

class FloodSegment {
  final List<LatLng> points;
  String level; // low, medium, high

  FloodSegment({
    required this.points,
    required this.level,
  });
}

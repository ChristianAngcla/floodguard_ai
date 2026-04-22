import 'package:latlong2/latlong.dart';
import '../models/flood_segment.dart';

List<FloodSegment> getInitialMarikinaFloods() {
  return [
    FloodSegment(
      level: "high",
      points: [
        LatLng(14.6538, 121.0965), // Marikina River
        LatLng(14.6552, 121.0978),
      ],
    ),
    FloodSegment(
      level: "high",
      points: [
        LatLng(14.6676, 121.0956), // Tumana
        LatLng(14.6689, 121.0972),
      ],
    ),
    FloodSegment(
      level: "medium",
      points: [
        LatLng(14.6769, 121.1065), // Nangka
        LatLng(14.6782, 121.1081),
      ],
    ),
    FloodSegment(
      level: "medium",
      points: [
        LatLng(14.6547, 121.0995), // Concepcion Uno
        LatLng(14.6559, 121.1010),
      ],
    ),
    FloodSegment(
      level: "low",
      points: [
        LatLng(14.6501, 121.1083), // Concepcion Dos
        LatLng(14.6514, 121.1098),
      ],
    ),
  ];
}

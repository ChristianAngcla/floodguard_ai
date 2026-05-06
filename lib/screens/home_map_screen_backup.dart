import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class City {
  final String name;
  final LatLng center;
  final Polygon polygon;

  City({required this.name, required this.center, required this.polygon});
}

class HomeMapScreen extends StatefulWidget {
  const HomeMapScreen({super.key});

  @override
  State<HomeMapScreen> createState() => _HomeMapScreenState();
}

class _HomeMapScreenState extends State<HomeMapScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final MapController _mapController = MapController();
  List<City> cities = [];
  int currentCityIndex = 0; // start with the first city
  List<Polygon> polygons = [];
  List<Polyline> floodLines = [];

  @override
  void initState() {
    super.initState();
    loadBoundaries();
    loadFloodLines();

    // Show welcome pop-up after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showWelcomePopup();
    });
  }

  // Load polygons function (same as before)
  Future<Polygon> loadPolygon(String assetPath, Color color) async {
    final data = await rootBundle.loadString(assetPath);
    final jsonData = jsonDecode(data);
    final coords = jsonData["geometry"]["coordinates"][0];
    List<LatLng> points = coords
        .map<LatLng>((c) => LatLng(c[1].toDouble(), c[0].toDouble()))
        .toList();
    return Polygon(
      points: points,
      color: color.withAlpha(30),
      borderColor: color,
      borderStrokeWidth: 3,
    );
  }

/*************  ✨ Windsurf Command ⭐  *************/
  /// Loads the boundaries of the floodguard areas from geojson files
  /// and adds them to the [polygons] list. The boundaries are
  /// colored according to the flood zone they represent.
  ///
  /// The boundaries are loaded from the following files:
  /// - "assets/geojson/quezon_city.geojson"
  /// - "assets/geojson/manila.geojson"
  /// - "assets/geojson/pasig.geojson"
  /// - "assets/geojson/marikina.geojson"
  ///
  /// The boundaries are colored as follows:
  /// - Blue: Quezon City
  /// - Red: Manila
  /// - Green: Pasig
  /// - Orange: Marikina
  ///
  /// After loading the boundaries, the state is updated to show them
  /// on the map.
/*******  44cdd2ad-60f8-4968-9c83-2b99809d36c1  *******/ void
      loadBoundaries() async {
    final quezonCityPolygon =
        await loadPolygon("assets/geojson/quezon_city.geojson", Colors.blue);
    final manilaPolygon =
        await loadPolygon("assets/geojson/manila.geojson", Colors.red);
    final pasigPolygon =
        await loadPolygon("assets/geojson/pasig.geojson", Colors.green);
    final marikinaPolygon =
        await loadPolygon("assets/geojson/marikina.geojson", Colors.orange);

    cities = [
      City(
          name: "Quezon City",
          center: LatLng(14.6760, 121.0437),
          polygon: quezonCityPolygon),
      City(
          name: "Manila",
          center: LatLng(14.5995, 120.9842),
          polygon: manilaPolygon),
      City(
          name: "Pasig",
          center: LatLng(14.5764, 121.0851),
          polygon: pasigPolygon),
      City(
          name: "Marikina",
          center: LatLng(14.6503, 121.1020),
          polygon: marikinaPolygon),
    ];

    setState(() {});
  }

  void nextCity() {
    setState(() {
      currentCityIndex = (currentCityIndex + 1) % cities.length;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mapController.move(cities[currentCityIndex].center, 13);
    });
  }

  void prevCity() {
    setState(() {
      currentCityIndex = (currentCityIndex - 1 + cities.length) % cities.length;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mapController.move(cities[currentCityIndex].center, 13);
    });
  }

  void _showFloodRisk(String cityName) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("$cityName Flood Risk"),
          content: const Text(
            "Flood risk is calculated based on historical data, rainfall, "
            "and current water levels. Stay alert and follow safety advisories.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  void loadFloodLines() {
    floodLines = [
      Polyline(
        points: [
          LatLng(14.6035, 120.9825),
          LatLng(14.6050, 120.9850),
          LatLng(14.6060, 120.9870),
        ],
        strokeWidth: 8, // thicker line
        color: Colors.blue.withOpacity(0.7), // orange stands out on map
      ),
      Polyline(
        points: [
          LatLng(14.6090, 120.9900),
          LatLng(14.6105, 120.9930),
        ],
        strokeWidth: 8,
        color: Colors.blue.withOpacity(0.7),
      ),
    ];

    setState(() {});
  }

  // Welcome pop-up
  void _showWelcomePopup() {
    showDialog(
      context: context,
      barrierDismissible: false, // user must choose an option
      builder: (context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: const EdgeInsets.all(16),
            height: 380,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // Logo
                Image.asset(
                  'assets/new_logo.jpg',
                  width: 80,
                  height: 80,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 16),

                // Title
                const Text(
                  "Welcome to FloodGuardAI",
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue),
                ),
                const SizedBox(height: 8),

                // Description
                const Text(
                  "Your predictive flood mapping and early warning system. "
                  "Search locations or choose which map you want to explore.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.black87),
                ),
                const SizedBox(height: 16),

                // Search bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.search, color: Colors.grey),
                      SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                              hintText: "Search for area or street",
                              border: InputBorder.none),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Map type buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        // Set map to weather mode (implement later)
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                      ),
                      child: const Text("Weather Map"),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        // Set map to flood mode (implement later)
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                      ),
                      child: const Text("Flood Map"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              center: cities.isNotEmpty
                  ? cities[currentCityIndex].center
                  : LatLng(14.5995, 120.9842),
              zoom: 12,
              onMapReady: () {
                print("Map is ready!");
              },
            ),
            children: [
              TileLayer(
                urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: "com.example.floodguard_ai",
              ),
              if (cities.isNotEmpty)
                PolygonLayer(polygons: [cities[currentCityIndex].polygon]),
              PolylineLayer(polylines: floodLines),
            ],
          ),
          Positioned(
            bottom: 20,
            left: 20,
            child: Row(
              children: [
                FloatingActionButton(
                  onPressed: prevCity,
                  child: const Icon(Icons.arrow_back),
                ),
                const SizedBox(width: 20),
                FloatingActionButton(
                  onPressed: nextCity,
                  child: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
          ),
          Positioned(
            top: 40,
            right: 20,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              elevation: 4,
              onPressed: () {
                _scaffoldKey.currentState?.openDrawer();
              },
              child: const Icon(Icons.menu, color: Colors.black),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.blue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'FloodGuardAI',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Predictive Flood Mapping',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.code),
              title: const Text('Source Code'),
              onTap: () async {
                final url = Uri.parse('https://github.com/your-repo');
                if (await canLaunchUrl(url)) launchUrl(url);
              },
            ),
            // (keep the rest exactly the same)
          ],
        ),
      ),
    );
  }
}

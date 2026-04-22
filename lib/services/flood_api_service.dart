import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/user_profile_model.dart';
import 'package:http/http.dart' as http;

/// 🌊 Flood Data Model - Represents one barangay's flood information
/// This data comes from your Python AI backend after it processes
/// real-time data from PAGASA (Philippine weather service)
class FloodData {
  final String barangay;
  final int riskLevel; // 0-100% from ML model
  final double rainfall; // mm/hour from PAGASA
  final double waterLevel; // current meters
  final double
      maxWaterLevel; // Critical Level (Dike Height), usually static 20.0m
  final String status; // safe/warning/danger
  final DateTime timestamp; // when data was processed

  FloodData({
    required this.barangay,
    required this.riskLevel,
    required this.rainfall,
    required this.waterLevel,
    required this.maxWaterLevel,
    required this.status,
    required this.timestamp,
  });

  factory FloodData.fromJson(Map<String, dynamic> json) {
    // Helper to safely parse numbers (handles String "12.5" and num 12.5)
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) {
        // Remove non-numeric characters (except dot) and parse
        return double.tryParse(value.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0.0;
      }
      return 0.0;
    }

    return FloodData(
      barangay: json['name'] ?? json['barangay'] ?? 'Unknown',
      riskLevel:
          parseDouble(json['flood_probability'] ?? json['risk_level']).toInt(),
      rainfall: parseDouble(json['local_rain'] ?? json['rainfall']),
      waterLevel: parseDouble(json['river_level'] ?? json['water_level']),
      maxWaterLevel: parseDouble(json['max_water_level'] ?? 10.0),
      status: (json['status'] ?? 'safe').toString().toLowerCase(),
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
    );
  }

  @override
  String toString() => 'FloodData($barangay: $riskLevel% risk)';
}

/// 🔗 Flood API Service - Communicates with Python Flask backend
///
/// This service handles all API calls to your Python AI server.
/// The server fetches real-time data from PAGASA and runs ML predictions.
///
/// 📡 Data Flow:
///    PAGASA → Python AI → Flask API → This Service → Flutter UI
///
/// 🔧 Configuration:
///    - For Emulator: Use 'http://10.0.2.2:5000/api'
///    - For Physical Device: Use your PC's IP (e.g., 'http://192.168.1.57:5000/api')
class FloodApiService {
  // Your backend server URL
  // The Flask server that processes PAGASA data
  // ⚠️ CHANGE THIS TO YOUR ACTUAL SERVER ADDRESS
  // For Android Emulator, use http://10.0.2.2:5000 instead of 127.0.0.1
  // For Physical Device, use your PC's IP address (e.g. http://192.168.1.5:5000)
  // Since you are using the Android Emulator, we use the special IP 10.0.2.2
  // which points to your computer's localhost from inside the emulator.
  // The port is 5000, as defined in your Python script.
  static String baseUrl = 'http://10.0.2.2:5000/api';

  // Timeout duration for API calls (don't wait forever)
  static const Duration _timeout = Duration(seconds: 30);

  // 💾 CACHE: Store data here so we don't fetch different random numbers
  static Map<String, FloodData>? _cachedData;
  static DateTime? _lastFetchTime;

  /// Helper to normalize names for robust comparison (matches web logic)
  /// e.g. "Concepcion Uno" -> "concepcionuno"
  /// e.g. "Concepcion_Uno" -> "concepcionuno"
  static String normalizeName(String name) {
    String s = name.trim().toLowerCase();
    // Handle "Sto." or "Sto " -> "santo" for robust matching
    s = s.replaceAll(RegExp(r'\bsto\.?\b'), 'santo');
    return s.replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  /// Helper to find data in a map using normqalized names
  static FloodData? findDataForBarangay(
      Map<String, FloodData> map, String name) {
    if (map.containsKey(name)) return map[name];
    final target = normalizeName(name);
    for (var key in map.keys) {
      if (normalizeName(key) == target) return map[key];
    }
    return null;
  }

  /// 🏥 Check if the API server is healthy and reachable
  ///
  /// Endpoint: GET /api/status
  /// Returns: { "status": "ok", "model_loaded": true, ... }
  ///
  /// Use this before making other requests to verify connection
  /// and that your ML model loaded successfully
  ///
  /// Returns: true if API is healthy and model is loaded, false otherwise
  static Future<bool> checkApiHealth() async {
    try {
      debugPrint('🔗 Checking API health at $baseUrl/status');

      final response =
          await http.get(Uri.parse('$baseUrl/status')).timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Check for 'status' == 'ok' OR presence of 'barangay_data' (new format)
        final isHealthy =
            data['status'] == 'ok' || data.containsKey('barangay_data');

        if (isHealthy) {
          debugPrint('✅ API is healthy');
        } else {
          debugPrint('⚠️ API returned unhealthy status');
        }

        return isHealthy;
      }

      debugPrint('⚠️ API health check failed: HTTP ${response.statusCode}');
      return false;
    } catch (e) {
      debugPrint('❌ API Health Check Failed: $e');
      debugPrint('💡 TIP: Check if server is running on host="0.0.0.0"');
      debugPrint(
          '💡 TIP: If using Physical Device, ensure _baseUrl uses your PC IP');
      return false;
    }
  }

  /// 📊 Fetch flood data for ALL barangays at once
  ///
  /// Endpoint: GET /api/flood-data
  ///
  /// This is what the API returns:
  /// [
  ///   {
  ///     "barangay": "Nangka",
  ///     "risk_level": 74,           ← From ML model (0-100%)
  ///     "rainfall": 61.0,           ← From PAGASA in mm
  ///     "water_level": 0.6,         ← From PAGASA in meters
  ///     "max_water_level": 19.9,    ← Reference level
  ///     "status": "warning",        ← Auto-calculated: safe/warning/danger
  ///     "timestamp": "2026-01-18T10:30:00"  ← When data was processed
  ///   },
  ///   { more barangays... }
  /// ]
  ///
  /// Returns: Map<barangay_name, FloodData>
  /// Used by: HomeMapScreen to populate entire map with real data
  static Future<Map<String, FloodData>> getAllBarangayFloodData(
      {bool forceRefresh = false}) async {
    try {
      // 1. Check if we have valid cached data (less than 2 minutes old)
      if (!forceRefresh && _cachedData != null && _lastFetchTime != null) {
        final age = DateTime.now().difference(_lastFetchTime!);
        if (age.inMinutes < 10) {
          debugPrint(
              '⚡ [Service] Using cached flood data (Age: ${age.inSeconds}s)');
          return _cachedData!;
        }
      }

      debugPrint('🔗 Fetching flood data for all barangays...');

      // 🚨 FIX: Use the correct endpoint for all flood data
      final response =
          await http.get(Uri.parse('$baseUrl/flood-data')).timeout(_timeout);

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);

        List<dynamic> list = [];

        if (decoded is Map<String, dynamic> &&
            decoded.containsKey('barangay_data')) {
          list = decoded['barangay_data'];
        } else if (decoded is List) {
          list = decoded;
        }

        final Map<String, FloodData> map = {};

        for (var item in list) {
          // The keys in main.py match FloodData.fromJson keys now
          final data = FloodData.fromJson(item);
          map[data.barangay] = data;

          // Log each barangay's risk
          final statusIcon = data.status == 'danger'
              ? '🔴'
              : data.status == 'warning'
                  ? '🟡'
                  : '🟢';
          debugPrint(
              '$statusIcon ${data.barangay} (ID: ${normalizeName(data.barangay)}): ${data.riskLevel}% risk | '
              'Rain: ${data.rainfall}mm | '
              'Water: ${data.waterLevel}m');
        }

        debugPrint('✅ Successfully received data for ${list.length} barangays');

        // 2. Save to cache
        _cachedData = map;
        _lastFetchTime = DateTime.now();

        return map;
      } else if (response.statusCode == 404) {
        debugPrint(
            '⚠️ 404 Not Found: Server is running but endpoint is missing.');
        debugPrint(
            '   👉 Your main.py seems to be missing the expected endpoint.');
        return {};
      } else {
        debugPrint('⚠️ Failed to load flood data: HTTP ${response.statusCode}');
        debugPrint('   Response body: ${response.body}');
        return {};
      }
    } catch (e) {
      debugPrint('❌ Error fetching all flood data: $e');
      debugPrint('💡 TIP: Check if server is running on 0.0.0.0 and port 5000');
      return {};
    }
  }

  /// 📍 Fetch flood data for ONE specific barangay
  ///
  /// Endpoint: GET /api/flood-data?barangay=Nangka
  /// Parameter: barangayName - name of barangay to query
  ///
  /// Returns: Single FloodData object for that barangay
  /// Used by: BarangayDetailsSheet when user taps a barangay on map
  static Future<FloodData?> getBarangayFloodData(String barangayName,
      {bool forceRefresh = false}) async {
    try {
      debugPrint('🔗 Fetching flood data for: $barangayName');

      // OPTIMIZATION: Check cache directly first to ensure consistency with Map
      if (!forceRefresh && _cachedData != null) {
        final cachedItem = findDataForBarangay(_cachedData!, barangayName);
        if (cachedItem != null) {
          final age = DateTime.now().difference(_lastFetchTime!);
          if (age.inMinutes < 10) {
            debugPrint(
                '⚡ [Service] Returning cached data for $barangayName: Rain=${cachedItem.rainfall}mm');
            return cachedItem;
          }
        }
      }

      // Since main.py doesn't support filtering, we fetch all and filter here
      final allData = await getAllBarangayFloodData(forceRefresh: forceRefresh);
      return findDataForBarangay(allData, barangayName);
    } catch (e) {
      debugPrint('❌ Error fetching barangay data: $e');
      return null;
    }
  }

  /// 🌡️ Predict flood risk for specific coordinates
  ///
  /// Endpoint: POST /api/predict
  /// Body: { "latitude": 14.67, "longitude": 121.1 }
  ///
  /// The API will:
  /// 1. Find which barangay these coords are in
  /// 2. Return flood data for that barangay
  ///
  /// Used by: ReportFloodSheet when user enters location manually
  static Future<FloodData?> predictForCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      debugPrint('🔗 Predicting for coordinates: $latitude, $longitude');

      final response = await http
          .post(
            Uri.parse('$baseUrl/predict'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'latitude': latitude,
              'longitude': longitude,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = FloodData.fromJson(jsonDecode(response.body));
        debugPrint(
            '✅ Prediction made: ${data.barangay} has ${data.riskLevel}% risk');
        return data;
      } else {
        debugPrint('⚠️ Prediction failed: HTTP ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Error making prediction: $e');
      return null;
    }
  }

  /// 💾 Save a new user's profile to the backend (MongoDB)
  ///
  /// Endpoint: POST /api/users
  /// Body: { "uid": "...", "email": "...", "barangay": "..." }
  ///
  /// Called after a successful Firebase registration to sync user data
  /// with your custom backend.
  static Future<bool> saveUserProfile({
    required String uid,
    required String email,
    required String barangay,
    required String firstName,
    required String lastName,
    required String username,
    required String phone,
    required String address,
    String? age,
    String? sex,
  }) async {
    try {
      debugPrint('🔗 Saving user profile to backend...');
      final response = await http
          .post(
            Uri.parse('$baseUrl/users'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'uid': uid,
              'email': email,
              'barangay': barangay,
              'first_name': firstName,
              'last_name': lastName,
              'username': username,
              'phone': phone,
              'address': address,
              'age': age,
              'sex': sex,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 201) {
        // 201 Created
        debugPrint('✅ User profile saved to MongoDB successfully.');
        return true;
      } else {
        debugPrint('⚠️ User profile save failed: HTTP ${response.statusCode}');
        debugPrint('   Response: ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error saving user profile: $e');
      return false;
    }
  }

  /// 📢 Submit a user-generated flood report to the backend
  ///
  /// Endpoint: POST /api/reports
  /// Body: { "location": "...", "isRaining": true, "isSafe": false, "uid": "..." }
  static Future<bool> submitFloodReport({
    required String location,
    required bool isRaining,
    required bool isSafe,
    required String uid,
  }) async {
    try {
      debugPrint('🔗 Submitting flood report...');
      final response = await http
          .post(
            Uri.parse('$baseUrl/reports'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'location': location,
              'isRaining': isRaining,
              'isSafe': isSafe,
              'uid': uid,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 201) {
        debugPrint('✅ Flood report submitted successfully.');
        return true;
      } else {
        debugPrint(
            '⚠️ Flood report submission failed: HTTP ${response.statusCode}');
        debugPrint('   Response: ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error submitting flood report: $e');
      return false;
    }
  }

  /// 👤 Fetch a user's profile from the backend
  ///
  /// Endpoint: GET /api/users/<uid>
  static Future<UserProfile?> getUserProfile(String uid) async {
    try {
      debugPrint('🔗 Fetching user profile for UID: $uid');
      final response =
          await http.get(Uri.parse('$baseUrl/users/$uid')).timeout(_timeout);

      if (response.statusCode == 200) {
        final profile = UserProfile.fromJson(jsonDecode(response.body));
        debugPrint(
            '✅ User profile loaded: ${profile.email} lives in ${profile.barangay}');
        return profile;
      } else {
        debugPrint(
            '⚠️ Failed to fetch user profile: HTTP ${response.statusCode}');
        debugPrint('   Response: ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Error fetching user profile: $e');
      return null;
    }
  }

  /// 🌤️ Get current weather conditions (optional)
  ///
  /// Endpoint: GET /api/weather
  /// Returns: Temperature, humidity, rainfall, wind speed
  ///
  /// Optional endpoint - can be used for weather widget display
  static Future<Map<String, dynamic>?> getWeather() async {
    try {
      debugPrint('🔗 Fetching weather data...');

      final response =
          await http.get(Uri.parse('$baseUrl/weather')).timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('✅ Current Weather: '
            '${data['temperature']}°C, '
            '${data['rainfall']}mm rainfall, '
            '${data['humidity']}% humidity');
        return data;
      } else {
        debugPrint('⚠️ Weather fetch failed: HTTP ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Error fetching weather: $e');
      return null;
    }
  }
}

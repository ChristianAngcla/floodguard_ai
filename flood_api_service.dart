import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class FloodData {
  final String barangay;
  final int riskLevel;
  final double rainfall;
  final double waterLevel;
  final double maxWaterLevel;
  final String status;
  final DateTime timestamp;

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
    return FloodData(
      barangay: json['barangay'] ?? 'Unknown',
      riskLevel: (json['risk_level'] ?? 0).toInt(),
      rainfall: (json['rainfall'] ?? 0.0).toDouble(),
      waterLevel: (json['water_level'] ?? 0.0).toDouble(),
      maxWaterLevel: (json['max_water_level'] ?? 20.0).toDouble(),
      status: json['status'] ?? 'safe',
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
    );
  }
}

class FloodApiService {
  // Base URL from your provided link
  // Note: We strip the query parameters (like ?fbclid=...) for the base URL
  static const String _baseUrl = 'https://floodguard-engine.onrender.com/api';

  /// Checks if the API is reachable and healthy
  /// Endpoint: GET /api/status
  static Future<bool> checkApiHealth() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/status'))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['status'] == 'ok';
      }
      return false;
    } catch (e) {
      debugPrint('❌ API Health Check Failed: $e');
      return false;
    }
  }

  /// Fetches flood data for all barangays
  /// Endpoint: GET /api/flood-data
  static Future<Map<String, FloodData>> getAllBarangayFloodData() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/flood-data'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> list = jsonDecode(response.body);
        final Map<String, FloodData> map = {};

        for (var item in list) {
          final data = FloodData.fromJson(item);
          map[data.barangay] = data;
        }
        return map;
      } else {
        debugPrint('⚠️ Failed to load flood data: ${response.statusCode}');
        return {};
      }
    } catch (e) {
      debugPrint('❌ Error fetching all flood data: $e');
      return {};
    }
  }

  /// Fetches flood data for a specific barangay
  /// Endpoint: GET /api/flood-data?barangay=Name
  static Future<FloodData> getBarangayFloodData(String barangayName) async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/flood-data?barangay=$barangayName'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return FloodData.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error fetching data for $barangayName: $e');
      // Return fallback mock data on error so UI doesn't crash
      return FloodData(
        barangay: barangayName,
        riskLevel: 0,
        rainfall: 0,
        waterLevel: 0,
        maxWaterLevel: 20,
        status: 'unknown',
        timestamp: DateTime.now(),
      );
    }
  }
}

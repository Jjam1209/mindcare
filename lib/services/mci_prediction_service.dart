import 'dart:convert';
import 'package:http/http.dart' as http;

class MCIPredictionService {
  // Default to localhost for development
  // For network access, change to your computer's IP address:
  // Example: 'http://192.168.1.100:8000'
  // To find your IP: Windows (ipconfig) or Mac/Linux (ifconfig)
  static const String baseUrl = 'http://127.0.0.1:8000';
  
  // Alternative: Use this method to set base URL dynamically
  static String _baseUrl = 'http://127.0.0.1:8000';
  static void setBaseUrl(String url) {
    _baseUrl = url;
  }
  
  static String get baseUrlDynamic => _baseUrl;
  
  /// Make MCI prediction using the ML model API
  /// 
  /// Returns a map with:
  /// - 'success': bool
  /// - 'label': 'MCI' or 'NoMCI'
  /// - 'probability': double (0.0 to 1.0)
  /// - 'confidence_percentage': double (0.0 to 100.0)
  /// - 'error': String (if success is false)
  static Future<Map<String, dynamic>> predictMCI(Map<String, dynamic> features) async {
    try {
      // Use dynamic URL if set, otherwise use const baseUrl
      final url = _baseUrl != 'http://127.0.0.1:8000' ? _baseUrl : baseUrl;
      final response = await http.post(
        Uri.parse('$url/predict'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'features': features}),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout: API server may be offline');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        return {
          'success': true,
          'label': data['label'] ?? 'Unknown',
          'probability': data['probability'] ?? 0.0,
          'confidence_percentage': data['confidence_percentage'] ?? 0.0,
        };
      } else {
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode} - ${response.body}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }

  /// Check if the API server is healthy
  static Future<bool> checkHealth() async {
    try {
      // Use dynamic URL if set, otherwise use const baseUrl
      final url = _baseUrl != 'http://127.0.0.1:8000' ? _baseUrl : baseUrl;
      final response = await http.get(
        Uri.parse('$url/health'),
      ).timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}


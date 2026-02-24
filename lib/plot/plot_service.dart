// lib/plot/plot_service.dart
import 'dart:convert';
import 'package:bananabi/plot/plot_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class PlotService {
  static String get _baseUrl {
    final testUrl = dotenv.env['TEST_URL'] ?? '';
    final base = testUrl.endsWith('/') ? testUrl : '$testUrl/';
    return '${base}api';
  }

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'ngrok-skip-browser-warning': 'true',
  };

  static Future<List<Plot>> listPlots() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/plots/'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Plot.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load plots: ${response.statusCode}');
    }
  }

  static Future<Plot> createPlot(Plot plot) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/plots/'),
      headers: _headers,
      body: jsonEncode(plot.toJson()),
    );
    if (response.statusCode == 201) {
      return Plot.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(
        'Failed to create plot: ${response.statusCode} ${response.body}',
      );
    }
  }

  static Future<Plot> getPlot(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/plots/$id/'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      return Plot.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 404) {
      throw Exception('Plot not found');
    } else {
      throw Exception('Failed to get plot: ${response.statusCode}');
    }
  }

  static Future<Plot> updatePlot(int id, Plot plot) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/plots/$id/'),
      headers: _headers,
      body: jsonEncode(plot.toJson()),
    );
    if (response.statusCode == 200) {
      return Plot.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(
        'Failed to update plot: ${response.statusCode} ${response.body}',
      );
    }
  }

  static Future<Plot> patchPlot(int id, Map<String, dynamic> fields) async {
    final response = await http.patch(
      Uri.parse('$_baseUrl/plots/$id/'),
      headers: _headers,
      body: jsonEncode(fields),
    );
    if (response.statusCode == 200) {
      return Plot.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(
        'Failed to patch plot: ${response.statusCode} ${response.body}',
      );
    }
  }

  static Future<void> deletePlot(int id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/plots/$id/'),
      headers: _headers,
    );
    if (response.statusCode != 204) {
      throw Exception('Failed to delete plot: ${response.statusCode}');
    }
  }

  static Future<List<Plot>> listFarmerPlots(int farmerId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/farmers/$farmerId/plots/'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Plot.fromJson(json)).toList();
    } else {
      throw Exception(
        'Failed to load farmer plots: ${response.statusCode}',
      );
    }
  }
}

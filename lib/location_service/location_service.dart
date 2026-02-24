import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class StateModel {
  final int id;
  final String code;
  final String nameEn;
  final String nameLocal;

  StateModel({
    required this.id,
    required this.code,
    required this.nameEn,
    required this.nameLocal,
  });

  factory StateModel.fromJson(Map<String, dynamic> json) {
    return StateModel(
      id: json['id'] as int,
      code: json['code'] as String,
      nameEn: json['name_en'] as String,
      nameLocal: json['name_local'] as String? ?? '',
    );
  }
}

class DistrictModel {
  final int id;
  final String code;
  final String nameEn;
  final String nameLocal;
  final int state;

  DistrictModel({
    required this.id,
    required this.code,
    required this.nameEn,
    required this.nameLocal,
    required this.state,
  });

  factory DistrictModel.fromJson(Map<String, dynamic> json) {
    return DistrictModel(
      id: json['id'] as int,
      code: json['code'] as String,
      nameEn: json['name_en'] as String,
      nameLocal: json['name_local'] as String? ?? '',
      state: json['state'] as int,
    );
  }
}

class TalukaModel {
  final int id;
  final String code;
  final String nameEn;
  final String nameLocal;
  final int district;

  TalukaModel({
    required this.id,
    required this.code,
    required this.nameEn,
    required this.nameLocal,
    required this.district,
  });

  factory TalukaModel.fromJson(Map<String, dynamic> json) {
    return TalukaModel(
      id: json['id'] as int,
      code: json['code'] as String,
      nameEn: json['name_en'] as String,
      nameLocal: json['name_local'] as String? ?? '',
      district: json['district'] as int,
    );
  }
}

class VillageModel {
  final int id;
  final String code;
  final String nameEn;
  final String nameLocal;
  final int taluka;

  VillageModel({
    required this.id,
    required this.code,
    required this.nameEn,
    required this.nameLocal,
    required this.taluka,
  });

  factory VillageModel.fromJson(Map<String, dynamic> json) {
    return VillageModel(
      id: json['id'] as int,
      code: json['code'] as String,
      nameEn: json['name_en'] as String,
      nameLocal: json['name_local'] as String? ?? '',
      taluka: json['taluka'] as int,
    );
  }
}


class LocationService {
  static const String _baseUrl = 'https://demand.bharatintelligence.ai';

  String get _token {
    final t = dotenv.env['DEMAND_TOKEN'];
    if (t == null || t.isEmpty) {
      throw Exception('DEMAND_TOKEN not found in env');
    }
    return t;
  }

  Map<String, String> get _headers => {
    'Authorization': 'Token $_token',
    'Content-Type': 'application/json',
  };

  Future<List<StateModel>> getStates() async {
    final uri = Uri.parse('$_baseUrl/loc/states/');
    final res = await http.get(uri, headers: _headers);
    if (res.statusCode != 200) {
      throw Exception('Failed to load states (${res.statusCode})');
    }
    final body = utf8.decode(res.bodyBytes);
    final List<dynamic> data = json.decode(body);
    return data
        .map((e) => StateModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<DistrictModel>> getDistricts() async {
    final uri = Uri.parse('$_baseUrl/loc/districts/');
    final res = await http.get(uri, headers: _headers);
    if (res.statusCode != 200) {
      throw Exception('Failed to load districts (${res.statusCode})');
    }
    final body = utf8.decode(res.bodyBytes);
    final List<dynamic> data = json.decode(body);
    return data
        .map((e) => DistrictModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<TalukaModel>> getTalukas({required String districtCode}) async {
    final uri =
    Uri.parse('$_baseUrl/loc/talukas/?district_code=$districtCode');
    final res = await http.get(uri, headers: _headers);
    if (res.statusCode != 200) {
      throw Exception('Failed to load talukas (${res.statusCode})');
    }
    final body = utf8.decode(res.bodyBytes);
    final List<dynamic> data = json.decode(body);
    return data
        .map((e) => TalukaModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<VillageModel>> getVillages({required String talukaCode}) async {
    final uri =
    Uri.parse('$_baseUrl/loc/villages/?taluka_code=$talukaCode');
    final res = await http.get(uri, headers: _headers);
    if (res.statusCode != 200) {
      throw Exception('Failed to load villages (${res.statusCode})');
    }
    final body = utf8.decode(res.bodyBytes);
    final List<dynamic> data = json.decode(body);
    return data
        .map((e) => VillageModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}


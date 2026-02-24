// lib/plot/plot_model.dart
class Plot {
  final int? id;
  final int farmer;
  final String name;
  final String village;
  final String taluka;
  final String district;
  final String areaAcres;
  final int? plantationCount;
  final String? plantationDate;
  final double? centerLat;
  final double? centerLng;
  final double? corner1Lat;
  final double? corner1Lng;
  final double? corner2Lat;
  final double? corner2Lng;
  final double? corner3Lat;
  final double? corner3Lng;
  final double? corner4Lat;
  final double? corner4Lng;
  final Map<String, dynamic>? boundaryGeojson;
  final String? createdAt;
  final String? updatedAt;

  Plot({
    this.id,
    required this.farmer,
    required this.name,
    required this.village,
    required this.taluka,
    required this.district,
    required this.areaAcres,
    required this.plantationDate,
    this.plantationCount,
    this.centerLat,
    this.centerLng,

    this.corner1Lat,
    this.corner1Lng,
    this.corner2Lat,
    this.corner2Lng,
    this.corner3Lat,
    this.corner3Lng,
    this.corner4Lat,
    this.corner4Lng,
    this.boundaryGeojson,
    this.createdAt,
    this.updatedAt,
  });

  static double? _numOrNull(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static int? _intOrNull(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  factory Plot.fromJson(Map<String, dynamic> json) {
    return Plot(
      id: json['id'] as int?,
      farmer: json['farmer'] ?? 0,
      name: json['name'] ?? '',
      village: json['village'] ?? '',
      taluka: json['taluka'] ?? '',
      district: json['district'] ?? '',
      plantationDate: json['plantation_date'],
      areaAcres: json['area_acres']?.toString() ?? '0',
      plantationCount: _intOrNull(json['plantation_count']),
      centerLat: _numOrNull(json['center_lat']),
      centerLng: _numOrNull(json['center_lng']),
      corner1Lat: _numOrNull(json['corner1_lat']),
      corner1Lng: _numOrNull(json['corner1_lng']),
      corner2Lat: _numOrNull(json['corner2_lat']),
      corner2Lng: _numOrNull(json['corner2_lng']),
      corner3Lat: _numOrNull(json['corner3_lat']),
      corner3Lng: _numOrNull(json['corner3_lng']),
      corner4Lat: _numOrNull(json['corner4_lat']),
      corner4Lng: _numOrNull(json['corner4_lng']),
      boundaryGeojson:
      json['boundary_geojson'] as Map<String, dynamic>?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'farmer': farmer,
      'name': name,
      'village': village,
      'taluka': taluka,
      'district': district,
      'area_acres': areaAcres,
      'plantation_count': plantationCount,
      'center_lat': centerLat,
      if (plantationDate != null) 'plantation_date': plantationDate, // Add this line
      'center_lng': centerLng,
      'corner1_lat': corner1Lat,
      'corner1_lng': corner1Lng,
      'corner2_lat': corner2Lat,
      'corner2_lng': corner2Lng,
      'corner3_lat': corner3Lat,
      'corner3_lng': corner3Lng,
      'corner4_lat': corner4Lat,
      'corner4_lng': corner4Lng,
      'boundary_geojson': boundaryGeojson,
    };
  }
}

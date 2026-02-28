// lib/farmer/farmer_model.dart
class Farmer {
  final int? id;
  final String clusterName;
  final String farmerName;
  final String contactNo;
  final String farmerVillage;
  final String farmerTaluka;
  final String farmerDistrict;
  final String farmerState;
  final int totalPlantationCount;
  final String plantationDate;
  final String tentativeHarvestingDate;
  final String remark;
  final double acreage;
  final String? createdAt;

  /// Marathi name of farmer (can be null if not yet translated)
  String? mrName;

  Farmer({
    this.id,
    required this.clusterName,
    required this.farmerName,
    required this.contactNo,
    required this.farmerVillage,
    required this.farmerTaluka,
    required this.farmerDistrict,
    required this.farmerState,
    required this.totalPlantationCount,
    required this.plantationDate,
    required this.tentativeHarvestingDate,
    this.remark = '',
    required this.acreage,
    this.createdAt,
    this.mrName,
  });

  /// Convenience constructor for placeholders
  factory Farmer.empty() => Farmer(
    id: null,
    clusterName: '',
    farmerName: '',
    contactNo: '',
    farmerVillage: '',
    farmerTaluka: '',
    farmerDistrict: '',
    farmerState: '',
    totalPlantationCount: 0,
    plantationDate: '',
    tentativeHarvestingDate: '',
    remark: '',
    acreage: 0.0,
    createdAt: null,
    mrName: '',
  );

  factory Farmer.fromJson(Map<String, dynamic> json) {
    final dynamic rawAcreage = json['acreage'];
    double parsedAcreage;
    if (rawAcreage is num) {
      parsedAcreage = rawAcreage.toDouble();
    } else if (rawAcreage is String) {
      parsedAcreage = double.tryParse(rawAcreage) ?? 0.0;
    } else {
      parsedAcreage = 0.0;
    }

    return Farmer(
      id: json['id'],
      clusterName: json['cluster_name'] ?? '',
      farmerName: json['farmer_name'] ?? '',
      contactNo: json['contact_no'] ?? '',
      farmerVillage: json['farmer_village'] ?? '',
      farmerTaluka: json['farmer_taluka'] ?? '',
      farmerDistrict: json['farmer_district'] ?? '',
      farmerState: json['farmer_state'] ?? '',
      totalPlantationCount: json['total_plantation_count'] ?? 0,
      plantationDate: json['plantation_date'] ?? '',
      tentativeHarvestingDate: json['tentative_harvesting_date'] ?? '',
      remark: json['remark'] ?? '',
      acreage: parsedAcreage,
      createdAt: json['created_at'],
      mrName: json['mr_name'], // parsed from API
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cluster_name': clusterName,
      'farmer_name': farmerName,
      'contact_no': contactNo,
      'farmer_village': farmerVillage,
      'farmer_taluka': farmerTaluka,
      'farmer_district': farmerDistrict,
      'farmer_state': farmerState,
      'total_plantation_count': totalPlantationCount,
      'plantation_date': plantationDate,
      'tentative_harvesting_date': tentativeHarvestingDate,
      'remark': remark,
      'acreage': acreage,
      'mr_name': mrName,
    };
  }

  Farmer copyWith({
    int? id,
    String? clusterName,
    String? farmerName,
    String? contactNo,
    String? farmerVillage,
    String? farmerTaluka,
    String? farmerDistrict,
    String? farmerState,
    int? totalPlantationCount,
    String? plantationDate,
    String? tentativeHarvestingDate,
    String? remark,
    double? acreage,
    String? createdAt,
    String? mrName,
  }) {
    return Farmer(
      id: id ?? this.id,
      clusterName: clusterName ?? this.clusterName,
      farmerName: farmerName ?? this.farmerName,
      contactNo: contactNo ?? this.contactNo,
      farmerVillage: farmerVillage ?? this.farmerVillage,
      farmerTaluka: farmerTaluka ?? this.farmerTaluka,
      farmerDistrict: farmerDistrict ?? this.farmerDistrict,
      farmerState: farmerState ?? this.farmerState,
      totalPlantationCount:
      totalPlantationCount ?? this.totalPlantationCount,
      plantationDate: plantationDate ?? this.plantationDate,
      tentativeHarvestingDate:
      tentativeHarvestingDate ?? this.tentativeHarvestingDate,
      remark: remark ?? this.remark,
      acreage: acreage ?? this.acreage,
      createdAt: createdAt ?? this.createdAt,
      mrName: mrName ?? this.mrName,
    );
  }
}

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
  });

  // Convenience constructor for placeholders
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
    };
  }
}

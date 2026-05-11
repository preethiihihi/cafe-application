class InventoryModel {
  final int id;
  final String createdBy;
  final String createdDate;
  final String lastModifiedBy;
  final String lastModifiedDate;
  final String materialName;
  final bool isActive;

  InventoryModel({
    required this.id,
    required this.createdBy,
    required this.createdDate,
    required this.lastModifiedBy,
    required this.lastModifiedDate,
    required this.materialName,
    required this.isActive,
  });

  factory InventoryModel.fromJson(Map<String, dynamic> json) {
    return InventoryModel(
      id: json['id'] ?? 0,
      createdBy: json['createdBy'] ?? '',
      createdDate: json['createdDate'] ?? '',
      lastModifiedBy: json['lastModifiedBy'] ?? '',
      lastModifiedDate: json['lastModifiedDate'] ?? '',
      materialName: json['materialName'] ?? '',
      isActive: json['isActive'] ?? true,
    );
  }
}

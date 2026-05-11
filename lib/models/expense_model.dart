class ExpenseModel {
  final int id;
  final String createdBy;
  final String createdDate;
  final String lastModifiedBy;
  final String lastModifiedDate;
  final String expenseDate;
  final int inventoryId;
  final String materialName;
  final double price;
  final double quantity;
  final double totalAmount;
  final String notes;
  final bool isActive;

  ExpenseModel({
    required this.id,
    required this.createdBy,
    required this.createdDate,
    required this.lastModifiedBy,
    required this.lastModifiedDate,
    required this.expenseDate,
    required this.inventoryId,
    required this.materialName,
    required this.price,
    required this.quantity,
    required this.totalAmount,
    required this.notes,
    required this.isActive,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'] ?? 0,
      createdBy: json['createdBy'] ?? '',
      createdDate: json['createdDate'] ?? '',
      lastModifiedBy: json['lastModifiedBy'] ?? '',
      lastModifiedDate: json['lastModifiedDate'] ?? '',
      expenseDate: json['expenseDate'] ?? '',
      inventoryId: json['inventoryId'] ?? 0,
      materialName: json['materialName'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      quantity: (json['quantity'] ?? 0.0).toDouble(),
      totalAmount: (json['totalAmount'] ?? 0.0).toDouble(),
      notes: json['notes'] ?? '',
      isActive: json['isActive'] ?? true,
    );
  }
}

class ExpensePayload {
  final int inventoryId;
  final double price;
  final double quantity;
  final String notes;
  final String expenseDate;

  ExpensePayload({
    required this.inventoryId,
    required this.price,
    required this.quantity,
    required this.notes,
    required this.expenseDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'inventoryId': inventoryId,
      'price': price,
      'quantity': quantity,
      'notes': notes,
      'expenseDate': expenseDate,
    };
  }
}

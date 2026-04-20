class OrderItemModel {
  final int id;
  final String createdBy;
  final String createdDate;
  final String lastModifiedBy;
  final String lastModifiedDate;
  final String productName;
  final double productPrice;
  final double productActualMadePrice;
  final int quantity;
  final double totalPrice;
  final String status;

  OrderItemModel({
    required this.id,
    required this.createdBy,
    required this.createdDate,
    required this.lastModifiedBy,
    required this.lastModifiedDate,
    required this.productName,
    required this.productPrice,
    required this.productActualMadePrice,
    required this.quantity,
    required this.totalPrice,
    required this.status,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] ?? 0,
      createdBy: json['createdBy'] ?? '',
      createdDate: json['createdDate'] ?? '',
      lastModifiedBy: json['lastModifiedBy'] ?? '',
      lastModifiedDate: json['lastModifiedDate'] ?? '',
      productName: json['productName'] ?? '',
      productPrice: (json['productPrice'] ?? 0).toDouble(),
      productActualMadePrice: (json['productActualMadePrice'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 0,
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      status: json['status'] ?? '',
    );
  }

  OrderItemModel copyWith({
    int? quantity,
    double? totalPrice,
    String? status,
  }) {
    return OrderItemModel(
      id: id,
      createdBy: createdBy,
      createdDate: createdDate,
      lastModifiedBy: lastModifiedBy,
      lastModifiedDate: lastModifiedDate,
      productName: productName,
      productPrice: productPrice,
      productActualMadePrice: productActualMadePrice,
      quantity: quantity ?? this.quantity,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
    );
  }
}

class OrderModel {
  final int id;
  final String createdBy;
  final String createdDate;
  final String lastModifiedBy;
  final String lastModifiedDate;
  final double totalAmount;
  final List<OrderItemModel> orderItems;

  OrderModel({
    required this.id,
    required this.createdBy,
    required this.createdDate,
    required this.lastModifiedBy,
    required this.lastModifiedDate,
    required this.totalAmount,
    required this.orderItems,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    var itemsList = json['orderItems'] as List? ?? [];
    List<OrderItemModel> mappedItems = itemsList.map((i) => OrderItemModel.fromJson(i)).toList();

    return OrderModel(
      id: json['id'] ?? 0,
      createdBy: json['createdBy'] ?? '',
      createdDate: json['createdDate'] ?? '',
      lastModifiedBy: json['lastModifiedBy'] ?? '',
      lastModifiedDate: json['lastModifiedDate'] ?? '',
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      orderItems: mappedItems,
    );
  }
}

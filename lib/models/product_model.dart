// ================= MODEL =================
class Product {
  final int id;
  final String productName;
  final double productPrice;
  final double productActualMadePrice;
  final String productImage;
  final bool isActive;

  Product({
    required this.id,
    required this.productName,
    required this.productPrice,
    required this.productActualMadePrice,
    required this.productImage,
    required this.isActive,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      productName: json['productName'] ?? '',
      productPrice: (json['productPrice'] ?? 0).toDouble(),
      productActualMadePrice: (json['productActualMadePrice'] ?? 0).toDouble(),
      productImage: json['productImage'] ?? '',
      isActive: json['isActive'] ?? false,
    );
  }
}

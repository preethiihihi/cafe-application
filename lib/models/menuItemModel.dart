class MenuItemModel {
  final int id;
  final String name;
  final double sellingPrice;
  final double purchasePrice;
  final String imageUrl;

  MenuItemModel({
    required this.id,
    required this.name,
    required this.sellingPrice,
    required this.purchasePrice,
    required this.imageUrl,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: json['id'],
      name: json['item_name'],
      sellingPrice: (json['selling_price'] as num).toDouble(),
      purchasePrice: (json['purchase_price'] as num).toDouble(),
      imageUrl: json['item_imageUrl'],
    );
  }
}

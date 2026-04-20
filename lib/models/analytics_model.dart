class ProductSummary {
  final int id;
  final String productName;

  ProductSummary({required this.id, required this.productName});

  factory ProductSummary.fromJson(Map<String, dynamic> json) {
    return ProductSummary(
      id: json['id'] ?? 0,
      productName: json['productName'] ?? '',
    );
  }
}

class ProfitChartData {
  final List<String> labels;
  final List<double> data;
  final double maxProfit;
  final double minProfit;

  ProfitChartData({
    required this.labels,
    required this.data,
    required this.maxProfit,
    required this.minProfit,
  });

  factory ProfitChartData.fromJson(Map<String, dynamic> json) {
    return ProfitChartData(
      labels: List<String>.from(json['labels'] ?? []),
      data: (json['data'] as List?)?.map((e) => (e as num).toDouble()).toList() ?? [],
      maxProfit: (json['maxProfit'] ?? 0.0).toDouble(),
      minProfit: (json['minProfit'] ?? 0.0).toDouble(),
    );
  }

  factory ProfitChartData.empty() {
    return ProfitChartData(labels: [], data: [], maxProfit: 0.0, minProfit: 0.0);
  }
}

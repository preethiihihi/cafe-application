class DashboardData {
  final double totalAmount;
  final double actualTotalAmount;
  final double profit;
  final int orderItemCount;

  DashboardData({
    required this.totalAmount,
    required this.actualTotalAmount,
    required this.profit,
    required this.orderItemCount,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      totalAmount: (json['totalAmount'] ?? 0.0).toDouble(),
      actualTotalAmount: (json['actualTotalAmount'] ?? 0.0).toDouble(),
      profit: (json['profit'] ?? 0.0).toDouble(),
      orderItemCount: (json['orderItemCount'] ?? 0).toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalAmount': totalAmount,
      'actualTotalAmount': actualTotalAmount,
      'profit': profit,
      'orderItemCount': orderItemCount,
    };
  }
}

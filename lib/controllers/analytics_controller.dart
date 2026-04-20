import 'package:get/get.dart';
import 'package:cafe_application/services/api_service.dart';
import 'package:cafe_application/models/analytics_model.dart';

class AnalyticsController extends GetxController {
  var productSummaries = <ProductSummary>[].obs;
  var chartData = ProfitChartData.empty().obs;

  var isLoadingProducts = false.obs;
  var isLoadingChart = false.obs;

  var selectedYear = DateTime.now().year.obs;
  var selectedProductId = RxnInt();
  var selectedReportType = 'monthly'.obs; // 'monthly' or 'yearly'

  @override
  void onInit() {
    super.onInit();
    fetchProductSummaries();
  }

  // 🍎 FETCH PRODUCT SUMMARIES
  Future<void> fetchProductSummaries() async {
    try {
      isLoadingProducts(true);
      final response = await ApiService().get('/api/product/active-summaries');

      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        productSummaries.assignAll(
          data.map((json) => ProductSummary.fromJson(json)).toList(),
        );

        // Auto-select first product if available
        if (productSummaries.isNotEmpty && selectedProductId.value == null) {
          selectedProductId.value = productSummaries.first.id;
          fetchProfitChart();
        }
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch products: $e");
    } finally {
      isLoadingProducts(false);
    }
  }

  // 📈 FETCH PROFIT CHART DATA
  Future<void> fetchProfitChart() async {
    if (selectedProductId.value == null) return;

    try {
      isLoadingChart(true);
      final response = await ApiService().get(
        '/api/dashboard/profit-chart',
        queryParameters: {
          'productId': selectedProductId.value,
          'reportType': selectedReportType.value,
          'year': selectedReportType.value == 'monthly'
              ? selectedYear.value
              : null,
        },
      );
      print("response of year ${response.data}");

      if (response.statusCode == 200) {
        chartData.value = ProfitChartData.fromJson(response.data);
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch analytics: $e");
    } finally {
      isLoadingChart(false);
    }
  }

  // 🔄 UPDATE FILTERS
  void setYear(int year) {
    selectedYear.value = year;
    fetchProfitChart();
  }

  void setProduct(int productId) {
    selectedProductId.value = productId;
    fetchProfitChart();
  }

  void setReportType(String type) {
    selectedReportType.value = type;
    fetchProfitChart();
  }
}

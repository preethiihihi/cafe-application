import 'package:cafe_application/models/dashboard_model.dart';
import 'package:cafe_application/services/api_service.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class DashboardController extends GetxController {
  final ApiService api = ApiService();
  var dashboardData = Rxn<DashboardData>();
  var isLoading = false.obs;

  // Selected Date Range
  var startDate = DateTime.now().obs;
  var endDate = DateTime.now().obs;

  @override
  void onInit() {
    super.onInit();
    fetchCurrentRangeData();
  }

  void fetchTodayData() => fetchCurrentRangeData();

  void fetchCurrentRangeData() {
    String start = DateFormat('yyyy-MM-dd').format(startDate.value);
    String end = DateFormat('yyyy-MM-dd').format(endDate.value);
    fetchDashboardData(start, end);
  }

  void updateRange(DateTime start, DateTime end) {
    startDate.value = start;
    endDate.value = end;
    fetchCurrentRangeData();
  }

  Future<void> fetchDashboardData(String startStr, String endStr) async {
    try {
      isLoading(true);
      final response = await api.get(
        "/api/dashboard/getOrderData",
        queryParameters: {
          "startDate": startStr,
          "endDate": endStr,
        },
      );

      if (response.statusCode == 200) {
        dashboardData.value = DashboardData.fromJson(response.data);
      } else {
        Get.snackbar('Error', 'Failed to load analytics data');
      }
    } catch (e) {
      print("Dashboard Controller Error: $e");
      Get.snackbar('Error', 'Could not fetch dashboard analytics');
    } finally {
      isLoading(false);
    }
  }
}

import 'package:flutter/material.dart';
import 'package:cafe_application/models/product_model.dart';
import 'package:cafe_application/services/api_service.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart' as dio;

// ================= CONTROLLER =================
class ProductController extends GetxController {
  var productList = <Product>[].obs;
  var isLoading = false.obs;
  var searchQuery = "".obs;
  final searchController = TextEditingController();

  final ApiService api = ApiService();

  @override
  void onInit() {
    super.onInit();
    // Debounce search to avoid hitting API on every keystroke
    debounce(searchQuery, (_) => fetchProducts(), time: const Duration(milliseconds: 500));
  }

  Future<void> fetchProducts() async {
    try {
      isLoading(true);

      final String endpoint = searchQuery.isEmpty 
          ? "/api/product/getall" 
          : "/api/product/search";
      
      final response = await api.get(
        endpoint,
        queryParameters: searchQuery.isEmpty ? null : {"name": searchQuery.value},
      );

      if (response.statusCode == 200) {
        List data = response.data;
        productList.value = data.map((e) => Product.fromJson(e)).toList();
      } else {
        Get.snackbar('Error', 'Failed to load products');
      }
    } catch (e) {
      print("error in menu list: $e");

      Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }

  // ================= DELETE PRODUCT =================
  Future<void> deleteProduct(int id) async {
    try {
      final response = await api.delete('/api/product/delete/$id');
      if (response.statusCode == 200 || response.statusCode == 204) {
        // Remove locally from list to instantly update UI
        productList.removeWhere((item) => item.id == id);
        Get.snackbar(
          'Success',
          'Menu item deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar('Error', 'Failed to delete menu item');
      }
    } catch (e) {
      if (e is dio.DioException) {
        print("DELETE PRODUCT ERROR RESPONSE: ${e.response?.data}");
      }
      print("error deleting menu item: $e");
      Get.snackbar('Error', 'Could not reach server to delete item');
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}

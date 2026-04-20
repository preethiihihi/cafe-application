import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:cafe_application/models/order_model.dart';
import 'package:cafe_application/services/api_service.dart';

class OrderController extends GetxController {
  var orders = <OrderModel>[].obs;
  var isLoading = false.obs;
  var hasMoreData = true.obs;
  var currentPage = 0.obs;
  final int pageSize = 10;

  @override
  void onInit() {
    super.onInit();
    fetchOrders(isRefresh: true);
  }

  Future<void> fetchOrders({bool isRefresh = false}) async {
    if (isLoading.value || (!hasMoreData.value && !isRefresh)) return;

    if (isRefresh) {
      currentPage.value = 0;
      hasMoreData.value = true;
      orders.clear();
    }

    isLoading.value = true;
    try {
      final response = await ApiService().get(
        '/api/orders/getAllOrders',
        queryParameters: {'page': currentPage.value, 'size': pageSize},
      );
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        List<OrderModel> newOrders = data
            .map((json) => OrderModel.fromJson(json))
            .toList();
        if (newOrders.length < pageSize) {
          hasMoreData.value = false;
        }

        orders.addAll(newOrders);
        currentPage.value++;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch orders: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ✅ UPDATE ITEM QUANTITY
  Future<bool> updateItemQty(int itemId, int qty) async {
    try {
      final response = await ApiService().put(
        '/api/orders/items/$itemId',
        null,
        queryParameters: {'qty': qty},
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update quantity: $e');
      return false;
    }
  }

  // ✅ UPDATE ITEM STATUS
  Future<bool> updateItemStatus(int itemId, String status) async {
    try {
      final response = await ApiService().put(
        '/api/orders/items/$itemId/status',
        null,
        queryParameters: {'status': status},
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update status: $e');
      return false;
    }
  }

  // 🗑️ DELETE FULL ORDER
  Future<bool> deleteOrder(int orderId) async {
    try {
      isLoading.value = true;
      final response = await ApiService().delete('/api/orders/$orderId');
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        // Remove from local list to avoid extra fetch
        orders.removeWhere((o) => o.id == orderId);
        Get.snackbar(
          'Success', 
          'Order #$orderId has been deleted',
          backgroundColor: Color(0xFFF1F8E9),
          colorText: Color(0xFF2E7D32),
          icon: Icon(Icons.check_circle_outline, color: Color(0xFF2E7D32)),
        );
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete order: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cafe_application/models/expense_model.dart';
import 'package:cafe_application/services/api_service.dart';

class GroupedExpense {
  final int inventoryId;
  final String materialName;
  final List<ExpenseModel> records;
  final double totalQuantity;
  final double totalAmount;

  GroupedExpense({
    required this.inventoryId,
    required this.materialName,
    required this.records,
    required this.totalQuantity,
    required this.totalAmount,
  });

  int get transactionCount => records.length;
}

class ExpenseController extends GetxController {
  var expenses = <ExpenseModel>[].obs;
  var groupedExpenses = <GroupedExpense>[].obs;
  var filteredExpenses = <ExpenseModel>[].obs;
  var isLoading = false.obs;
  var searchQuery = "".obs;
  var selectedDate = "".obs;
  var selectedInventoryId = Rxn<int>();
  var expandedIds = <int>{}.obs;

  void toggleExpansion(int id) {
    if (expandedIds.contains(id)) {
      expandedIds.remove(id);
    } else {
      expandedIds.add(id);
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchExpenses();
    debounce(
      searchQuery,
      (_) => _filterExpenses(),
      time: const Duration(milliseconds: 300),
    );
  }

  Future<void> fetchExpenses() async {
    isLoading.value = true;
    try {
      Map<String, dynamic> query = {};
      if (selectedDate.isNotEmpty) query['date'] = selectedDate.value;
      if (selectedInventoryId.value != null)
        query['inventoryId'] = selectedInventoryId.value;

      final response = await ApiService().get(
        '/api/expense/getall',
        queryParameters: query,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        final list = data.map((json) => ExpenseModel.fromJson(json)).toList();

        // 🛡️ Deduplicate by ID to prevent UI repetition
        final uniqueMap = {for (var item in list) item.id: item};
        expenses.assignAll(uniqueMap.values.toList());

        // Clear expanded state when fetching new data
        expandedIds.clear();

        _filterExpenses();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch expenses: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void setDate(String date) {
    selectedDate.value = date;
    fetchExpenses();
  }

  void setInventoryId(int? id) {
    selectedInventoryId.value = id;
    fetchExpenses();
  }

  void clearFilters() {
    selectedDate.value = "";
    selectedInventoryId.value = null;
    fetchExpenses();
  }

  void _filterExpenses() {
    List<ExpenseModel> filtered;
    if (searchQuery.isEmpty) {
      filtered = expenses;
    } else {
      filtered = expenses.where((e) =>
          e.materialName.toLowerCase().contains(searchQuery.value.toLowerCase())).toList();
    }
    
    filteredExpenses.assignAll(filtered);

    // 🔄 Grouping Logic
    final groups = <int, List<ExpenseModel>>{};
    for (var e in filtered) {
      groups.putIfAbsent(e.inventoryId, () => []).add(e);
    }

    final groupedList = groups.entries.map((entry) {
      final records = entry.value;
      final totalQty = records.fold(0.0, (sum, e) => sum + e.quantity);
      final totalAmt = records.fold(0.0, (sum, e) => sum + e.totalAmount);
      return GroupedExpense(
        inventoryId: entry.key,
        materialName: records.first.materialName,
        records: records,
        totalQuantity: totalQty,
        totalAmount: totalAmt,
      );
    }).toList();

    groupedExpenses.assignAll(groupedList);
  }

  Future<bool> placeExpenses(List<ExpensePayload> payload) async {
    isLoading.value = true;
    try {
      final response = await ApiService().post(
        '/api/expense/place',
        data: payload.map((e) => e.toJson()).toList(),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar(
          'Success',
          'Expense placed successfully',
          backgroundColor: const Color(0xFFF1F8E9),
          colorText: const Color(0xFF2E7D32),
          icon: const Icon(
            Icons.check_circle_outline,
            color: Color(0xFF2E7D32),
          ),
        );
        fetchExpenses(); // Refresh list
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to place expense: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}

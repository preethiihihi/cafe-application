import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cafe_application/models/inventory_model.dart';
import 'package:cafe_application/models/expense_model.dart';
import 'package:cafe_application/services/api_service.dart';

class InventoryController extends GetxController {
  var inventoryList = <InventoryModel>[].obs;
  var filteredList = <InventoryModel>[].obs;
  var isLoading = false.obs;
  var searchQuery = "".obs;
  final TextEditingController searchController = TextEditingController();

  // "Cart" for purchases - Map of inventoryId to ExpensePayload
  var purchaseItems = <int, ExpensePayload>{}.obs;

  // Controllers for inline editing to maintain focus and state
  final Map<int, TextEditingController> qtyControllers = {};
  final Map<int, TextEditingController> priceControllers = {};

  @override
  void onInit() {
    super.onInit();
    if (inventoryList.isEmpty) {
      fetchInventory();
    }

    // Setup search listener
    debounce(
      searchQuery,
      (_) => _filterInventory(),
      time: const Duration(milliseconds: 300),
    );
  }

  Future<void> fetchInventory() async {
    isLoading.value = true;
    try {
      final response = await ApiService().get('/api/inventory/getall');
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        inventoryList.assignAll(
          data.map((json) => InventoryModel.fromJson(json)).toList(),
        );
        _filterInventory();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch inventory: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _filterInventory() {
    if (searchQuery.isEmpty) {
      filteredList.assignAll(inventoryList);
    } else {
      filteredList.assignAll(
        inventoryList.where(
          (item) => item.materialName.toLowerCase().contains(
            searchQuery.value.toLowerCase(),
          ),
        ),
      );
    }
  }

  Future<InventoryModel?> addMasterItem(String name) async {
    isLoading.value = true;
    try {
      final response = await ApiService().post(
        '/api/inventory/add',
        data: {'materialName': name, 'isActive': true},
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final newItem = InventoryModel.fromJson(response.data);
        inventoryList.add(newItem);
        _filterInventory();
        return newItem;
      }
      return null;
    } catch (e) {
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  void addToPurchase(int id, double price, double qty, String notes) {
    // 1. Create controllers FIRST to avoid null check errors during UI rebuild
    if (!qtyControllers.containsKey(id)) {
      qtyControllers[id] = TextEditingController(
        text: qty == 0 ? "" : qty.toString(),
      );
      priceControllers[id] = TextEditingController(
        text: price == 0 ? "" : price.toString(),
      );
    }

    // 2. Update observable list to trigger UI rebuild
    purchaseItems[id] = ExpensePayload(
      inventoryId: id,
      price: price,
      quantity: qty,
      notes: notes,
      expenseDate: "",
    );
  }

  void updateInline(int id) {
    final qty = double.tryParse(qtyControllers[id]?.text ?? "0") ?? 0.0;
    final price = double.tryParse(priceControllers[id]?.text ?? "0") ?? 0.0;
    final existingNotes = purchaseItems[id]?.notes ?? "";

    purchaseItems[id] = ExpensePayload(
      inventoryId: id,
      price: price,
      quantity: qty,
      notes: existingNotes,
      expenseDate: "",
    );
    purchaseItems.refresh(); // Force UI update for totals etc.
  }

  void removeFromPurchase(int id) {
    purchaseItems.remove(id);
    qtyControllers[id]?.dispose();
    priceControllers[id]?.dispose();
    qtyControllers.remove(id);
    priceControllers.remove(id);
  }

  bool isInPurchase(int id) => purchaseItems.containsKey(id);

  void clearPurchase() {
    purchaseItems.clear();
    for (var c in qtyControllers.values) {
      c.dispose();
    }
    for (var c in priceControllers.values) {
      c.dispose();
    }
    qtyControllers.clear();
    priceControllers.clear();
  }

  @override
  void onClose() {
    for (var c in qtyControllers.values) {
      c.dispose();
    }
    for (var c in priceControllers.values) {
      c.dispose();
    }
    super.onClose();
  }
}

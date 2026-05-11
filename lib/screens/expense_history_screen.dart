import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:cafe_application/controllers/expense_controller.dart';
import 'package:cafe_application/controllers/inventory_controller.dart';
import 'package:cafe_application/models/inventory_model.dart';
import 'package:cafe_application/widgets/expense_history_card.dart';

class ExpenseHistoryScreen extends StatelessWidget {
  const ExpenseHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final expenseController = Get.put(ExpenseController());
    final inventoryController = Get.put(InventoryController());

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        title: Text("Inventory History 🧾", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => expenseController.fetchExpenses(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildEnhancedFilterBar(context, expenseController, inventoryController),
          Expanded(
            child: Obx(() {
              if (expenseController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (expenseController.groupedExpenses.isEmpty) {
                return _buildEmptyState(expenseController);
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: expenseController.groupedExpenses.length,
                itemBuilder: (context, index) {
                  return ExpenseHistoryCard(
                    groupedExpense: expenseController.groupedExpenses[index],
                    controller: expenseController,
                  );
                },
              );
            }),
          ),
          _buildTotalSummary(expenseController),
        ],
      ),
    );
  }

  Widget _buildEnhancedFilterBar(BuildContext context, ExpenseController expenseController, InventoryController inventoryController) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Date Filter Card
              Expanded(
                child: Obx(() => _buildFilterTile(
                      title: "By Date",
                      value: expenseController.selectedDate.isEmpty ? "All Time" : expenseController.selectedDate.value,
                      icon: Icons.calendar_month,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2023),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          expenseController.setDate(DateFormat('yyyy-MM-dd').format(picked));
                        }
                      },
                      onClear: expenseController.selectedDate.isEmpty ? null : () => expenseController.setDate(""),
                    )),
              ),
              const SizedBox(width: 12),
              // Material Filter Card
              Expanded(
                child: Obx(() {
                  final selectedItem = inventoryController.inventoryList.firstWhereOrNull(
                    (item) => item.id == expenseController.selectedInventoryId.value,
                  );
                  return _buildFilterTile(
                    title: "By Material",
                    value: selectedItem?.materialName ?? "All Items",
                    icon: Icons.inventory_2,
                    onTap: () => _showMaterialPicker(context, expenseController, inventoryController),
                    onClear: expenseController.selectedInventoryId.value == null ? null : () => expenseController.setInventoryId(null),
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTile({
    required String title,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
    VoidCallback? onClear,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFDFBF7),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFE3D5CA)),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 14, color: const Color(0xFFA68A73)),
                    const SizedBox(width: 6),
                    Text(title, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[600], fontWeight: FontWeight.w500)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF4A3C31)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            if (onClear != null)
              Positioned(
                right: -10,
                top: -10,
                child: IconButton(
                  onPressed: onClear,
                  icon: const Icon(Icons.cancel, size: 18, color: Colors.redAccent),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showMaterialPicker(BuildContext context, ExpenseController expenseController, InventoryController inventoryController) {
    final searchController = TextEditingController();
    var filteredList = RxList<InventoryModel>.from(inventoryController.inventoryList);

    Get.bottomSheet(
      Container(
        height: Get.height * 0.7,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            Text("Select Material", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: searchController,
              onChanged: (val) {
                filteredList.assignAll(inventoryController.inventoryList.where((item) => item.materialName.toLowerCase().contains(val.toLowerCase())).toList());
              },
              decoration: InputDecoration(
                hintText: "Search materials...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFFFDFBF7),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Obx(() => ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final item = filteredList[index];
                      return ListTile(
                        leading: const Icon(Icons.inventory_2_outlined, color: Color(0xFFA68A73)),
                        title: Text(item.materialName, style: GoogleFonts.poppins()),
                        trailing: expenseController.selectedInventoryId.value == item.id ? const Icon(Icons.check_circle, color: Color(0xFFA68A73)) : null,
                        onTap: () {
                          expenseController.setInventoryId(item.id);
                          Get.back();
                        },
                      );
                    },
                  )),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildTotalSummary(ExpenseController controller) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: BoxDecoration(
        color: const Color(0xFFF5EBE1), // Lighter Cream-Mocha
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Total Expenses",
                style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF8B735B)),
              ),
              Obx(() => Text(
                    "${controller.filteredExpenses.length} Records",
                    style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF4A3C31)),
                  )),
            ],
          ),
          Obx(() {
            final total = controller.filteredExpenses.fold(0.0, (sum, item) => sum + item.totalAmount);
            return Text(
              "₹${total.toStringAsFixed(2)}",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 26,
                color: const Color(0xFFA68A73), // Original Mocha for the price
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ExpenseController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: const Color(0xFFF5EBE1), shape: BoxShape.circle),
            child: const Icon(Icons.history_toggle_off, size: 48, color: Color(0xFFA68A73)),
          ),
          const SizedBox(height: 24),
          Text("No Records Found", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF4A3C31))),
          const SizedBox(height: 8),
          Text(
            "Try adjusting your filters to find what\nyou're looking for.",
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 24),
          TextButton.icon(
            onPressed: () => controller.clearFilters(),
            icon: const Icon(Icons.clear_all),
            label: const Text("Clear Filters"),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFA68A73)),
          ),
        ],
      ),
    );
  }
}

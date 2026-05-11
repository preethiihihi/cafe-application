import 'package:cafe_application/controllers/inventory_controller.dart';
import 'package:cafe_application/screens/purchase_review_screen.dart';
import 'package:cafe_application/widgets/inventory_item_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class InventoryScreen extends StatelessWidget {
  final bool selectMode;

  const InventoryScreen({super.key, this.selectMode = false});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InventoryController());

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        title: Text(selectMode ? "Purchase Inventory 🛒" : "Master Inventory 📦"),
      ),
      body: Column(
        children: [
          _buildSearchBar(controller),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.filteredList.isEmpty) {
                return _buildEmptyState();
              }

              return RefreshIndicator(
                onRefresh: () => controller.fetchInventory(),
                color: const Color(0xFFA68A73),
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: controller.filteredList.length,
                  itemBuilder: (context, index) {
                    final item = controller.filteredList[index];
                    return Obx(() {
                      final isSelected = controller.isInPurchase(item.id);
                      return InventoryItemCard(
                        item: item,
                        controller: controller,
                        isSelected: isSelected,
                        onAdd: () => _showPurchasePopup(context, controller, item),
                        onRemove: () => controller.removeFromPurchase(item.id),
                        onEdit: () => _showPurchasePopup(context, controller, item),
                      );
                    });
                  },
                ),
              );
            }),
          ),
          if (selectMode)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Obx(() => ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFA68A73),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: controller.purchaseItems.isEmpty
                        ? null
                        : () => Get.to(() => const PurchaseReviewScreen()),
                    child: Text(
                      "Review Purchase (${controller.purchaseItems.length})",
                      style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  )),
            ),
        ],
      ),
    );
  }

  void _showPurchasePopup(BuildContext context, InventoryController controller, item, {String? customTitle}) {
    final qtyController = TextEditingController(text: controller.purchaseItems[item.id]?.quantity.toString() ?? "");
    final priceController = TextEditingController(text: controller.purchaseItems[item.id]?.price.toString() ?? "");
    final notesController = TextEditingController(text: controller.purchaseItems[item.id]?.notes ?? "");

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          customTitle ?? "Purchase ${item.materialName}",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Quantity", hintText: "Enter quantity"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Price (per unit)", hintText: "Enter price"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(labelText: "Notes", hintText: "Optional notes"),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              final qty = double.tryParse(qtyController.text) ?? 0.0;
              final price = double.tryParse(priceController.text) ?? 0.0;
              if (qty > 0 && price > 0) {
                controller.addToPurchase(item.id, price, qty, notesController.text);
                Get.back();
              } else {
                Get.snackbar("Error", "Please enter valid quantity and price");
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _showAddMasterItemDialog(BuildContext context, InventoryController controller) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Add Master Material", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(hintText: "Enter material name (e.g. Milk, Sugar)"),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                final name = nameController.text;
                Get.back(); // Close Add Master dialog

                final newItem = await controller.addMasterItem(name);

                if (newItem != null) {
                  Get.snackbar('Success', 'Material added: ${newItem.materialName}');
                  
                  // Show purchase popup
                  _showPurchasePopup(
                    Get.context!,
                    controller,
                    newItem,
                    customTitle: "Do you want to purchase ${newItem.materialName}?",
                  );
                } else {
                  Get.snackbar('Error', 'Failed to add material. Please try again.');
                }
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(InventoryController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller.searchController,
              onChanged: (val) => controller.searchQuery.value = val,
              decoration: InputDecoration(
                hintText: "Search materials...",
                hintStyle: GoogleFonts.poppins(fontSize: 13),
                prefixIcon: const Icon(Icons.search, color: Color(0xFFA68A73)),
                filled: true,
                fillColor: const Color(0xFFFDFBF7),
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE3D5CA)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE3D5CA)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFA68A73),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: () => _showAddMasterItemDialog(Get.context!, controller),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.brown[200]),
          const SizedBox(height: 16),
          Text(
            "No Materials Found",
            style: GoogleFonts.poppins(color: Colors.brown[800], fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

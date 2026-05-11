import 'package:cafe_application/controllers/inventory_controller.dart';
import 'package:cafe_application/controllers/expense_controller.dart';
import 'package:cafe_application/models/expense_model.dart';
import 'package:cafe_application/widgets/inventory_item_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class PurchaseReviewScreen extends StatefulWidget {
  const PurchaseReviewScreen({super.key});

  @override
  State<PurchaseReviewScreen> createState() => _PurchaseReviewScreenState();
}

class _PurchaseReviewScreenState extends State<PurchaseReviewScreen> {
  final inventoryController = Get.find<InventoryController>();
  final expenseController = Get.put(ExpenseController());
  DateTime _selectedDate = DateTime.now();

  Future<void> _submitPurchase() async {
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    
    List<ExpensePayload> finalPayload = inventoryController.purchaseItems.values.map((item) {
      return ExpensePayload(
        inventoryId: item.inventoryId,
        price: item.price,
        quantity: item.quantity,
        notes: item.notes,
        expenseDate: dateStr,
      );
    }).toList();

    final success = await expenseController.placeExpenses(finalPayload);
    if (success) {
      inventoryController.clearPurchase();
      Get.offAllNamed('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        title: const Text("Review Purchase 📋"),
      ),
      body: Column(
        children: [
          _buildDatePicker(),
          Expanded(
            child: Obx(() {
              if (inventoryController.purchaseItems.isEmpty) {
                return _buildEmptyState();
              }
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: inventoryController.purchaseItems.length,
                itemBuilder: (context, index) {
                  final id = inventoryController.purchaseItems.keys.elementAt(index);
                  final item = inventoryController.purchaseItems[id]!;
                  final masterItem = inventoryController.inventoryList.firstWhere((m) => m.id == id);
                  
                  return InventoryItemCard(
                    item: masterItem,
                    controller: inventoryController,
                    isSelected: true,
                    onAdd: () {}, // Not needed here as it's already selected
                    onRemove: () => inventoryController.removeFromPurchase(id),
                    onEdit: () => _showEditPopup(context, masterItem, item),
                  );
                },
              );
            }),
          ),
          _buildTotalAndSubmit(),
        ],
      ),
    );
  }

  Widget _buildDatePicker() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE3D5CA)),
      ),
      child: InkWell(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: _selectedDate,
            firstDate: DateTime(2020),
            lastDate: DateTime.now(),
          );
          if (picked != null) {
            setState(() => _selectedDate = picked);
          }
        },
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: Color(0xFFA68A73), size: 20),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Purchase Date", style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
                Text(
                  DateFormat('MMMM d, yyyy').format(_selectedDate),
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF4A3C31)),
                ),
              ],
            ),
            const Spacer(),
            const Icon(Icons.arrow_drop_down, color: Color(0xFFA68A73)),
          ],
        ),
      ),
    );
  }

  void _showEditPopup(BuildContext context, masterItem, ExpensePayload item) {
    final qtyController = TextEditingController(text: item.quantity.toString());
    final priceController = TextEditingController(text: item.price.toString());
    final notesController = TextEditingController(text: item.notes);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Edit ${masterItem.materialName}", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Quantity"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Price (per unit)"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(labelText: "Notes"),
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
                inventoryController.addToPurchase(masterItem.id, price, qty, notesController.text);
                Get.back();
              }
            },
            child: const Text("Save"),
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
          Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.brown[200]),
          const SizedBox(height: 16),
          Text("Your purchase list is empty", style: GoogleFonts.poppins(color: Colors.brown[800])),
          TextButton(onPressed: () => Get.back(), child: const Text("Go back to Inventory")),
        ],
      ),
    );
  }

  Widget _buildTotalAndSubmit() {
    return Obx(() {
      double grandTotal = 0;
      for (var item in inventoryController.purchaseItems.values) {
        grandTotal += (item.price * item.quantity);
      }

      if (inventoryController.purchaseItems.isEmpty) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Grand Total", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text("₹${grandTotal.toStringAsFixed(2)}", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 20, color: const Color(0xFFA68A73))),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA68A73),
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: expenseController.isLoading.value ? null : _submitPurchase,
                child: expenseController.isLoading.value
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text("Place Purchase", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      );
    });
  }
}

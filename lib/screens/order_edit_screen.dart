import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cafe_application/controllers/order_controller.dart';
import 'package:cafe_application/models/order_model.dart';
import 'package:intl/intl.dart';

import 'package:cafe_application/widgets/order_item_edit_card.dart';

class OrderEditScreen extends StatefulWidget {
  final OrderModel order;
  const OrderEditScreen({super.key, required this.order});

  @override
  State<OrderEditScreen> createState() => _OrderEditScreenState();
}

class _OrderEditScreenState extends State<OrderEditScreen> {
  final OrderController orderController = Get.find<OrderController>();
  final TextEditingController orderNumberController = TextEditingController();

  late List<OrderItemModel> items;
  final Map<int, Timer> _debounceTimers = {};
  final Set<int> _syncingItems = {};
  final List<Function> _apiQueue = [];
  bool _isProcessingQueue = false;

  Future<void> _processQueue() async {
    if (_isProcessingQueue) return;
    _isProcessingQueue = true;
    while (_apiQueue.isNotEmpty) {
      final task = _apiQueue.removeAt(0);
      await task();
    }
    if (mounted) {
      setState(() {
        _isProcessingQueue = false;
      });
    } else {
      _isProcessingQueue = false;
    }
  }

  @override
  void initState() {
    super.initState();
    items = List.from(widget.order.orderItems);
    orderNumberController.text = widget.order.id.toString();
  }

  @override
  void dispose() {
    for (var timer in _debounceTimers.values) {
      timer.cancel();
    }
    _debounceTimers.clear();
    orderNumberController.dispose();
    super.dispose();
  }

  // ✅ OPTIMISTIC QTY UPDATE
  void _updateQuantityOptimistically(int index, int newQty) {
    if (newQty < 1) return;

    final item = items[index];
    final originalQty = item.quantity;
    final itemId = item.id;

    setState(() {
      items[index] = items[index].copyWith(
        quantity: newQty,
        totalPrice: item.productPrice * newQty,
      );
    });

    _debounceTimers[itemId]?.cancel();

    _debounceTimers[itemId] = Timer(const Duration(milliseconds: 1000), () {
      _apiQueue.add(() async {
        if (!mounted) return;
        setState(() => _syncingItems.add(itemId));

        final success = await orderController.updateItemQty(itemId, newQty);

        if (!success) {
          if (mounted) {
            setState(() {
              items[index] = items[index].copyWith(
                quantity: originalQty,
                totalPrice: item.productPrice * originalQty,
              );
            });
          }
          Get.snackbar(
            "Update Failed",
            "Could not update quantity for ${item.productName}",
            backgroundColor: Colors.red[100],
            colorText: Colors.red[800],
            snackPosition: SnackPosition.BOTTOM,
          );
        }

        if (mounted) {
          setState(() {
            _syncingItems.remove(itemId);
            _debounceTimers.remove(itemId);
          });
        }
      });
      _processQueue();
    });
  }

  // ✅ OPTIMISTIC STATUS UPDATE
  void _updateStatusOptimistically(int index, String newStatus) async {
    final item = items[index];
    final originalStatus = item.status;
    final itemId = item.id;

    setState(() {
      items[index] = items[index].copyWith(status: newStatus);
      _syncingItems.add(itemId);
    });

    _apiQueue.add(() async {
      if (!mounted) return;
      final success = await orderController.updateItemStatus(itemId, newStatus);

      if (!success) {
        if (mounted) {
          setState(() {
            items[index] = items[index].copyWith(status: originalStatus);
          });
        }
        Get.snackbar(
          "Update Failed",
          "Could not update status for ${item.productName}",
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
          snackPosition: SnackPosition.BOTTOM,
        );
      }

      if (mounted) {
        setState(() => _syncingItems.remove(itemId));
      }
    });
    _processQueue();
  }

  // 🗑️ DELETE FULL ORDER
  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFDFBF7),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Color(0xFFFFF1F0), shape: BoxShape.circle),
                child: const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                "Cancel Order",
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: const Color(0xFF4A3C31)),
              ),
            ],
          ),
          content: Text(
            "Are you sure you want to completely delete Order #${widget.order.id}? This action cannot be undone.",
            style: GoogleFonts.poppins(color: const Color(0xFF4A3C31), fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              style: TextButton.styleFrom(foregroundColor: const Color(0xFFA68A73)),
              child: Text("Keep Order", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx); // Close dialog
                final success = await orderController.deleteOrder(widget.order.id);
                if (success && mounted) {
                  Navigator.pop(context); // Go back to Order List
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: Text("Delete Order", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Format full date with year
    String fullDate = "";
    try {
      final dateTime = DateTime.parse(widget.order.createdDate);
      fullDate = DateFormat('MMM d, yyyy • h:mm a').format(dateTime);
    } catch (_) {
      fullDate = widget.order.createdDate;
    }

    // Calculate live total from current items
    double currentTotal = items.fold(0, (sum, item) => sum + item.totalPrice);

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        title: Text("Edit Order", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFFA68A73),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
            onPressed: () => _showDeleteConfirmation(context),
            tooltip: "Delete Order",
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: Column(
        children: [
          // ================= ORDER INFO SECTION (Unboxed but Structured) =================
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Row(
              children: [
                // Icon Circle
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF5EBE1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.receipt_long_rounded, color: Color(0xFFA68A73), size: 28),
                ),
                const SizedBox(width: 16),
                
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Order ID: #${widget.order.id}",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF4A3C31),
                        ),
                      ),
                      Text(
                        fullDate,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFFBC9C82),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Divider(height: 1, thickness: 1, color: Color(0xFFF5EBE1)),
          ),

          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(Icons.restaurant_menu_rounded, size: 18, color: Color(0xFFA68A73)),
                const SizedBox(width: 8),
                Text(
                  "Order Items",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF4A3C31),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFF5EBE1), borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    "${items.length} Items",
                    style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF4A3C31), fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 12),

          // ================= ITEM LIST =================
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return OrderItemEditCard(
                  item: item,
                  isSyncing: _syncingItems.contains(item.id),
                  onQuantityChanged: (newQty) => _updateQuantityOptimistically(index, newQty),
                  onStatusChanged: (newStatus) => _updateStatusOptimistically(index, newStatus),
                );
              },
            ),
          ),

          // ================= BOTTOM FOOTER (Total & Save) =================
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Final Total",
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w500),
                    ),
                    Text(
                      "₹${currentTotal.toStringAsFixed(1)}",
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        color: const Color(0xFF4A3C31),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      backgroundColor: const Color(0xFFA68A73),
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      "Save & Sync Order",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

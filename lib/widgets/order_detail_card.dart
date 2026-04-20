import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cafe_application/models/order_model.dart';
import 'package:cafe_application/screens/order_edit_screen.dart';
import 'package:cafe_application/controllers/order_controller.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class OrderDetailsCard extends StatefulWidget {
  final OrderModel order;

  const OrderDetailsCard({super.key, required this.order});

  @override
  State<OrderDetailsCard> createState() => _OrderDetailsCardState();
}

class _OrderDetailsCardState extends State<OrderDetailsCard>
    with SingleTickerProviderStateMixin {
  bool isExpanded = false;

  void toggleExpand() {
    setState(() {
      isExpanded = !isExpanded;
    });
  }

  String _formatCurrency(double amount) {
    if (amount >= 10000000) {
      return "₹${(amount / 10000000).toInt()} Cr";
    } else if (amount >= 1000000) {
      return "₹${(amount / 100000).toInt()} L";
    } else if (amount > 10000) {
      return "₹${(amount / 1000).toInt()} K";
    } else {
      // Show up to 2 decimal points, but remove if .00
      String formatted = amount.toStringAsFixed(2);
      if (formatted.endsWith('.00')) {
        return "₹${amount.toInt()}";
      } else if (formatted.endsWith('0')) {
        return "₹${amount.toStringAsFixed(1)}";
      }
      return "₹$formatted";
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderNumber = widget.order.id.toString();
    final totalAmount = widget.order.totalAmount;

    // Format date/time
    String formattedDate = "";
    try {
      final dateTime = DateTime.parse(widget.order.createdDate);
      formattedDate = DateFormat('h:mm a • MMM d').format(dateTime);
    } catch (e) {
      formattedDate = widget.order.createdDate;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            _buildHeader(orderNumber, formattedDate, totalAmount),

            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: _buildExpandedContent(),
              crossFadeState: isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String orderNumber, String date, double total) {
    return InkWell(
      onTap: toggleExpand,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Order ID & Icon
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFDFBF7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                color: Color(0xFFA68A73),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Order #$orderNumber",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: const Color(0xFF4A3C31), // Dark Brown
                    ),
                  ),
                  Text(
                    date,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFFBC9C82), // Light Brown
                    ),
                  ),
                ],
              ),
            ),

            // Price & Status Icon
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width:
                      90, // Fixed width to prevent pushing others, scales down if longer
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      _formatCurrency(total),
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600, // Semi-bold
                        fontSize: 18,
                        color: const Color(0xFF4A3C31), // Dark Brown
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Details",
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFFA68A73),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: 16,
                      color: const Color(0xFFA68A73),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(width: 8),

            // Edit Button
            IconButton(
              icon: const Icon(
                Icons.edit_note_rounded,
                color: Color(0xFFBC9C82),
              ),
              onPressed: () {
                Get.to(() => OrderEditScreen(order: widget.order))?.then((_) {
                  Get.find<OrderController>().fetchOrders(isRefresh: true);
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedContent() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      color: const Color(0xFFFDFBF7).withOpacity(0.5),
      child: Column(
        children: [
          const Divider(height: 24),
          if (widget.order.orderItems.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                "No items in this order",
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
              ),
            )
          else
            ...widget.order.orderItems
                .map((item) => _buildItemRow(item))
                .toList(),

          const SizedBox(height: 8),

          // --- Quick Footer ---
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                "Items: ${widget.order.orderItems.length}",
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[400],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemRow(OrderItemModel item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFFE3D5CA),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF4A3C31),
                  ),
                ),
                Text(
                  "${item.quantity} x ₹${item.productPrice}",
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            "₹${item.totalPrice.toStringAsFixed(1)}",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600, // Semi-bold
              fontSize: 14,
              color: const Color(0xFF4A3C31), // Dark Brown
            ),
          ),
        ],
      ),
    );
  }
}

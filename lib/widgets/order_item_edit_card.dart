import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cafe_application/models/order_model.dart';
import 'package:shimmer/shimmer.dart';

class OrderItemEditCard extends StatelessWidget {
  final OrderItemModel item;
  final Function(int) onQuantityChanged;
  final Function(String) onStatusChanged;
  final bool isSyncing;

  const OrderItemEditCard({
    super.key,
    required this.item,
    required this.onQuantityChanged,
    required this.onStatusChanged,
    this.isSyncing = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          _buildContent(context),
          if (isSyncing)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Shimmer.fromColors(
                  baseColor: const Color(0xFFE3D5CA).withOpacity(0.4), // Theme-colored tint
                  highlightColor: Colors.white.withOpacity(0.9), // Bright shine
                  child: Container(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final bool isCancelled = item.status == "CANCELLED";

    return Column(
        children: [
          // ================= TOP SECTION =================
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Cup Icon
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDFBF7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.coffee_rounded, color: Color(0xFFA68A73), size: 24),
                ),
                const SizedBox(width: 12),

                // Name & Price Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600, // Semi-bold
                          fontSize: 15,
                          color: const Color(0xFF4A3C31),
                        ),
                      ),
                      Text(
                        "₹${item.productPrice} per unit",
                        style: GoogleFonts.poppins(color: const Color(0xFFA68A73), fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),

                // Qty Selector
                Container(
                  decoration: BoxDecoration(
                    color: isCancelled ? Colors.grey[100] : const Color(0xFFFDFBF7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isCancelled ? Colors.grey[300]! : const Color(0xFFE3D5CA)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildMiniBtn(Icons.remove, () {
                        if (!isCancelled && !isSyncing) onQuantityChanged(item.quantity - 1);
                      }, isCancelled),
                      Text("${item.quantity}", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: isCancelled ? Colors.grey : const Color(0xFF4A3C31))),
                      _buildMiniBtn(Icons.add, () {
                        if (!isCancelled && !isSyncing) onQuantityChanged(item.quantity + 1);
                      }, isCancelled),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(height: 1, thickness: 0.5, color: Color(0xFFF5EBE1)),

          // ================= BOTTOM SECTION =================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Subtotal
                Text(
                  "Subtotal: ₹${item.totalPrice.toStringAsFixed(1)}",
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600, // Semi-bold
                    fontSize: 13, 
                    color: const Color(0xFF4A3C31), // Dark Brown
                  ),
                ),

                // Status Dropdown
                Row(
                  children: [
                    if (isSyncing)
                      const Padding(
                        padding: EdgeInsets.only(right: 8.0),
                        child: SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFA68A73))),
                      ),
                    Container(
                      height: 30,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: item.status == "CANCELLED" ? Colors.red[50] : const Color(0xFFFDFBF7),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: item.status == "CANCELLED" ? Colors.red[100]! : const Color(0xFFE3D5CA)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: (item.status == "PLACED" || item.status == "CANCELLED") ? item.status : "PLACED",
                          icon: const Icon(Icons.arrow_drop_down, size: 18, color: Color(0xFFA68A73)),
                          dropdownColor: Colors.white,
                          style: GoogleFonts.poppins(
                            color: item.status == "CANCELLED" ? Colors.red[700] : const Color(0xFFA68A73),
                            fontWeight: FontWeight.w600, // Semi-bold
                            fontSize: 12,
                          ),
                          items: ["PLACED", "CANCELLED"]
                              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) onStatusChanged(val);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
  }

  Widget _buildMiniBtn(IconData icon, VoidCallback onTap, bool isCancelled) {
    return InkWell(
      onTap: isCancelled ? null : onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, size: 14, color: isCancelled ? Colors.grey : const Color(0xFFA68A73)),
      ),
    );
  }
}

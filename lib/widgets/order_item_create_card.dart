import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cafe_application/controllers/cart_controller.dart';

class OrderItemCreateCard extends StatelessWidget {
  final CartItem item;
  final CartController cart;

  const OrderItemCreateCard({
    super.key,
    required this.item,
    required this.cart,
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
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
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
                        item.productName ?? "Unknown Product",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: const Color(0xFF4A3C31),
                        ),
                      ),
                      Text(
                        "₹${item.productPrice ?? 0} per unit",
                        style: GoogleFonts.poppins(color: const Color(0xFFA68A73), fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),

                // Qty Selector
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDFBF7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE3D5CA)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildMiniBtn(Icons.remove, () => cart.removeItem(item.productId)),
                      Text("${item.qty}", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
                      _buildMiniBtn(Icons.add, () => cart.addItem(item.productId, item.productName ?? "", item.productPrice ?? 0)),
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
                Text(
                  "Subtotal: ₹${item.totalPrice.toStringAsFixed(1)}",
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600, 
                    fontSize: 13, 
                    color: const Color(0xFF4A3C31), // Dark Brown
                  ),
                ),
                
                // Quick Remove Button
                InkWell(
                  onTap: () => cart.cartItems.removeWhere((e) => e.productId == item.productId),
                  child: Row(
                    children: [
                      const Icon(Icons.delete_outline_rounded, size: 14, color: Colors.redAccent),
                      const SizedBox(width: 4),
                      Text(
                        "Remove",
                        style: GoogleFonts.poppins(fontSize: 11, color: Colors.redAccent, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, size: 14, color: const Color(0xFFA68A73)),
      ),
    );
  }
}

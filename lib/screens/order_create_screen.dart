import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cafe_application/controllers/cart_controller.dart';
import 'package:cafe_application/controllers/dashboard_controller.dart';
import 'package:cafe_application/controllers/order_controller.dart';
import 'package:cafe_application/screens/product_list_screen.dart';
import 'package:cafe_application/widgets/order_item_create_card.dart';

class OrderCreateScreen extends StatelessWidget {
  OrderCreateScreen({super.key});

  final CartController cart = Get.find<CartController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        title: Text("Create Order", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFFA68A73),
        elevation: 0,
        centerTitle: true,
      ),

      body: Column(
        children: [
          // ================= ORDER INFO SECTION (Unboxed) =================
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
                  child: const Icon(Icons.add_shopping_cart_rounded, color: Color(0xFFA68A73), size: 28),
                ),
                const SizedBox(width: 16),
                
                // Input Field Integrated
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "NEW ORDER",
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFA68A73),
                          letterSpacing: 1.2,
                        ),
                      ),
                      TextFormField(
                        initialValue: cart.orderNumber.value,
                        onChanged: (val) => cart.orderNumber.value = val,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF4A3C31),
                        ),
                        decoration: InputDecoration(
                          hintText: "Enter Order #",
                          hintStyle: GoogleFonts.poppins(color: Colors.grey[300], fontSize: 16),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // ================= ADD PRODUCTS BUTTON =================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: InkWell(
              onTap: () {
                // If we came from the Menu, just go back. Otherwise, go to Menu.
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Get.to(() => const ProductScreen(fromCart: true));
                }
              },
              borderRadius: BorderRadius.circular(15),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: const Color(0xFFE3D5CA)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_circle_outline_rounded, color: Color(0xFFA68A73), size: 20),
                    const SizedBox(width: 10),
                    Text(
                      "Add Products from Menu",
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFA68A73),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Divider(height: 1, thickness: 1, color: Color(0xFFF5EBE1)),
          ),
          const SizedBox(height: 16),

          // ================= SECTION TITLE =================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(Icons.restaurant_menu_rounded, size: 18, color: Color(0xFFA68A73)),
                const SizedBox(width: 8),
                Text(
                  "Selected Items",
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF4A3C31),
                  ),
                ),
                const Spacer(),
                Obx(() => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFF5EBE1), borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    "${cart.cartItems.length} Items",
                    style: GoogleFonts.poppins(fontSize: 10, color: const Color(0xFF4A3C31), fontWeight: FontWeight.w600),
                  ),
                )),
              ],
            ),
          ),
          
          const SizedBox(height: 12),

          // ================= ITEM LIST =================
          Expanded(
            child: Obx(() {
              if (cart.cartItems.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_basket_outlined, size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text(
                        "No items added to order",
                        style: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 13),
                      ),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: cart.cartItems.length,
                itemBuilder: (context, index) {
                  final item = cart.cartItems[index];
                  return OrderItemCreateCard(item: item, cart: cart);
                },
              );
            }),
          ),

          // ================= BOTTOM FOOTER (Save & Total) =================
          Obx(() => Container(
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
                      "Estimated Total",
                      style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600], fontWeight: FontWeight.w500),
                    ),
                    Text(
                      "₹${cart.totalAmount.toStringAsFixed(1)}",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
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
                    onPressed: cart.isPlacingOrder.value || cart.cartItems.isEmpty
                        ? null
                        : () async {
                            final success = await cart.createOrder();
                            if (success) {
                              if (Get.isRegistered<DashboardController>()) {
                                Get.find<DashboardController>().fetchTodayData();
                              }
                              if (Get.isRegistered<OrderController>()) {
                                Get.find<OrderController>().fetchOrders(isRefresh: true);
                              }
                              Navigator.pop(context);
                            }
                          },
                    child: cart.isPlacingOrder.value
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text(
                            "Confirm Order",
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

import 'package:cafe_application/controllers/product_controller.dart';
import 'package:cafe_application/controllers/cart_controller.dart';
import 'package:cafe_application/screens/order_create_screen.dart';
import 'package:cafe_application/screens/product_create_screen.dart';
import 'package:cafe_application/widgets/management_product_card.dart';
import 'package:cafe_application/widgets/order_product_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class ProductScreen extends StatefulWidget {
  final bool fromCart;

  const ProductScreen({super.key, this.fromCart = false});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final ProductController controller = Get.put(ProductController());
  final CartController cart = Get.put(CartController(), permanent: true);

  @override
  void initState() {
    super.initState();
    controller.fetchProducts();
  }

  // ================= SAVE ORDER =================
  Future<void> saveOrder() async {
    try {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => OrderCreateScreen()),
      );
    } catch (e) {
      Get.snackbar("Error", e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        title: Text("Menu 🍽️", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFFA68A73),
        elevation: 0,
      ),

      body: Column(
        children: [
          // ================= SEARCH BAR =================
          _buildSearchBar(),

          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.productList.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off_rounded, size: 64, color: Colors.brown[200]),
                      const SizedBox(height: 16),
                      Text(
                        "No Items Found",
                        style: GoogleFonts.poppins(color: Colors.brown[800], fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        "Try a different search term",
                        style: GoogleFonts.poppins(color: Colors.brown[400], fontSize: 12),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  await controller.fetchProducts();
                },
                color: const Color(0xFFA68A73),
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: controller.productList.length,
                  itemBuilder: (context, index) {
                    final product = controller.productList[index];

                    if (widget.fromCart) {
                      return Obx(() => OrderProductCard(
                            product: product,
                            quantity: cart.getQty(product.id),
                            onAdd: () => cart.addItem(product.id, product.productName, product.productPrice),
                            onRemove: () => cart.removeItem(product.id),
                            onManualChanged: (qty) => cart.setQty(product.id, product.productName, product.productPrice, qty),
                          ));
                    } else {
                      return ManagementProductCard(
                        product: product,
                        onEdit: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductCreateScreen(
                                isEdit: true,
                                product: product,
                              ),
                            ),
                          );
                          controller.fetchProducts();
                        },
                        onDelete: () => _showDeleteConfirmationDialog(
                          context,
                          product.id,
                          product.productName,
                        ),
                      );
                    }
                  },
                ),
              );
            }),
          ),

          // ================= SAVE BUTTON =================
          if (widget.fromCart)
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA68A73),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: saveOrder,
                  child: Text(
                    "Save Order",
                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context, int productId, String productName) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFDFBF7),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 28),
              const SizedBox(width: 8),
              Text(
                "Delete Item",
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: const Color(0xFF4A3C31), fontSize: 16),
              ),
            ],
          ),
          content: Text(
            "Are you sure you want to completely remove '$productName' from the menu?",
            style: GoogleFonts.poppins(color: const Color(0xFF4A3C31), fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              style: TextButton.styleFrom(foregroundColor: const Color(0xFFA68A73)),
              child: Text("Cancel", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                controller.deleteProduct(productId);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              child: Text("Delete", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller.searchController,
        onChanged: (val) => controller.searchQuery.value = val,
        decoration: InputDecoration(
          hintText: "Search menu items...",
          hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 12),
          prefixIcon: const Icon(Icons.search, color: Color(0xFFA68A73)),
          suffixIcon: Obx(() => controller.searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: () {
                    controller.searchController.clear();
                    controller.searchQuery.value = "";
                  },
                )
              : const SizedBox.shrink()),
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
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFA68A73), width: 1.5),
          ),
        ),
      ),
    );
  }
}

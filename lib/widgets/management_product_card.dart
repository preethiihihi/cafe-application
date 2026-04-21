import 'package:cafe_application/models/product_model.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ManagementProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ManagementProductCard({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ================= IMAGE (Larger) =================
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                product.productImage ?? "",
                height: 65,
                width: 65,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 65,
                    width: 65,
                    color: const Color(0xFFFDFBF7),
                    child: const Icon(Icons.fastfood, color: Color(0xFFA68A73), size: 30),
                  );
                },
              ),
            ),

            const SizedBox(width: 18),

            // ================= DETAILS =================
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name & Active Tag
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.productName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 15, // Reduced size
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF4A3C31),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: product.isActive ? Colors.green[50] : Colors.red[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.isActive ? "ACTIVE" : "HIDDEN",
                          style: GoogleFonts.poppins(
                            color: product.isActive ? Colors.green[700] : Colors.red[700],
                            fontSize: 9, // Reduced size
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),

                  // Dual Prices
                  Row(
                    children: [
                      // Selling Price
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Selling",
                            style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.w500),
                          ),
                          Text(
                            "₹${product.productPrice}",
                            style: GoogleFonts.poppins(
                              fontSize: 14, // Reduced size
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFA68A73),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(width: 20), // Adjusted space
                      
                      // Purchase Price
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Purchase",
                            style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.w500),
                          ),
                          Text(
                            "₹${product.productActualMadePrice}",
                            style: GoogleFonts.poppins(
                              fontSize: 14, // Reduced size
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFBC9C82),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ================= ACTIONS =================
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Color(0xFFA68A73), size: 24), // Reduced icon size
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onSelected: (value) {
                if (value == 'edit') {
                  onEdit();
                } else if (value == 'delete') {
                  onDelete();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      const Icon(Icons.edit, size: 18, color: Color(0xFFA68A73)),
                      const SizedBox(width: 10),
                      Text("Edit", style: GoogleFonts.poppins(fontSize: 13)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                      const SizedBox(width: 10),
                      Text(
                        "Delete",
                        style: GoogleFonts.poppins(fontSize: 13, color: Colors.redAccent),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

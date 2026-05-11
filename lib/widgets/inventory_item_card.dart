import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cafe_application/controllers/inventory_controller.dart';
import 'package:cafe_application/models/inventory_model.dart';

class InventoryItemCard extends StatelessWidget {
  final InventoryModel item;
  final InventoryController controller;
  final bool isSelected;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onEdit;

  const InventoryItemCard({
    super.key,
    required this.item,
    required this.controller,
    required this.isSelected,
    required this.onAdd,
    required this.onRemove,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFFDFBF7) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? const Color(0xFFA68A73) : const Color(0xFFF5EBE1),
          width: isSelected ? 1.5 : 1,
        ),
        boxShadow: [
          if (isSelected)
            BoxShadow(color: const Color(0xFFA68A73).withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: CircleAvatar(
              radius: 20,
              backgroundColor: isSelected ? const Color(0xFFA68A73) : const Color(0xFFF5EBE1),
              child: Icon(
                Icons.inventory_2_rounded, 
                size: 20, 
                color: isSelected ? Colors.white : const Color(0xFFA68A73)
              ),
            ),
            title: Text(
              item.materialName, 
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold, 
                fontSize: 15, 
                color: const Color(0xFF4A3C31)
              )
            ),
            trailing: isSelected 
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit_note_rounded, size: 24, color: Color(0xFFA68A73)), onPressed: onEdit),
                    IconButton(icon: const Icon(Icons.delete_outline_rounded, size: 22, color: Colors.redAccent), onPressed: onRemove),
                  ],
                )
              : ElevatedButton(
                  onPressed: onAdd,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA68A73),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    minimumSize: const Size(60, 36),
                  ),
                  child: Text("Add", style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold)),
                ),
            onTap: !isSelected ? onAdd : null,
          ),
          if (isSelected)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  _buildCompactInput(controller.qtyControllers[item.id]!, "Qty"),
                  const SizedBox(width: 10),
                  _buildCompactInput(controller.priceControllers[item.id]!, "Price", prefix: "₹"),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text("TOTAL", style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey)),
                      Text(
                        "₹${((double.tryParse(controller.qtyControllers[item.id]?.text ?? "0") ?? 0) * (double.tryParse(controller.priceControllers[item.id]?.text ?? "0") ?? 0)).toStringAsFixed(1)}",
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w900, color: const Color(0xFFA68A73)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCompactInput(TextEditingController ctrl, String label, {String? prefix}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.bold, color: const Color(0xFFA68A73))),
        const SizedBox(height: 4),
        SizedBox(
          width: 85,
          height: 38,
          child: TextField(
            controller: ctrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => controller.updateInline(item.id),
            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              prefixText: prefix,
              prefixStyle: GoogleFonts.poppins(color: const Color(0xFFA68A73), fontWeight: FontWeight.bold),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE3D5CA))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE3D5CA))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFA68A73))),
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cafe_application/models/expense_model.dart';
import 'package:cafe_application/controllers/expense_controller.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ExpenseHistoryCard extends StatelessWidget {
  final GroupedExpense groupedExpense;
  final ExpenseController controller;

  const ExpenseHistoryCard({
    super.key,
    required this.groupedExpense,
    required this.controller,
  });

  static const List<IconData> _iconPool = [
    Icons.local_cafe,
    Icons.inventory_2,
    Icons.bakery_dining,
    Icons.set_meal,
    Icons.icecream,
    Icons.restaurant,
    Icons.liquor,
    Icons.egg,
    Icons.grain,
    Icons.water_drop,
    Icons.soup_kitchen,
    Icons.lunch_dining,
  ];

  String _formatDateTime(String dateStr) {
    try {
      final dateTime = DateTime.parse(dateStr);
      return DateFormat('dd MMM, hh:mm a').format(dateTime);
    } catch (e) {
      return "-- --, --:--";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isExpanded = controller.expandedIds.contains(groupedExpense.inventoryId);
      final icon = _iconPool[groupedExpense.inventoryId % _iconPool.length];

      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFA68A73).withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5EBE1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: const Color(0xFFA68A73), size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                groupedExpense.materialName,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: const Color(0xFF4A3C31),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                "${groupedExpense.totalQuantity} units • ${groupedExpense.transactionCount} records",
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF8B735B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "₹${groupedExpense.totalAmount.toStringAsFixed(2)}",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                                color: const Color(0xFFA68A73),
                              ),
                            ),
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => controller.toggleExpansion(groupedExpense.inventoryId),
                                borderRadius: BorderRadius.circular(4),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        isExpanded ? "Less" : "More",
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: Colors.grey[400],
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      Icon(
                                        isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                        size: 18,
                                        color: Colors.grey[400],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 8), // Reduced overall padding
                decoration: BoxDecoration(
                  color: const Color(0xFFFDFBF7),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
                ),
                child: Column(
                  children: [
                    const Divider(color: Color(0xFFE3D5CA), height: 1),
                    const SizedBox(height: 8),
                    // 📜 Table spread across width
                    Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: MediaQuery.of(context).size.width - 32, // Match card width
                          ),
                          child: Table(
                            defaultColumnWidth: const IntrinsicColumnWidth(),
                            children: [
                              TableRow(
                                decoration: const BoxDecoration(color: Color(0xFFF5EBE1)),
                                children: [
                                  _tableHeaderCell("Date & Time"),
                                  _tableHeaderCell("Qty"),
                                  _tableHeaderCell("Price"),
                                  _tableHeaderCell("Note"),
                                ],
                              ),
                              ...groupedExpense.records.asMap().entries.map((entry) {
                                final index = entry.key;
                                final record = entry.value;
                                final isEven = index % 2 == 0;
                                return TableRow(
                                  decoration: BoxDecoration(
                                    color: isEven ? Colors.white : const Color(0xFFFDFBF7),
                                  ),
                                  children: [
                                    _tableDataCell(_formatDateTime(record.createdDate)),
                                    _tableDataCell("${record.quantity}"),
                                    _tableDataCell("₹${record.price}"),
                                    _tableDataCell(record.notes.isEmpty ? "-" : record.notes),
                                  ],
                                );
                                }).toList(),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.swipe_left, size: 12, color: Colors.grey[400]),
                        const SizedBox(width: 4),
                        Text(
                          "Swipe for details",
                          style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[400]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            ),
          ],
        ),
      );
    });
  }

  Widget _tableHeaderCell(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10), // Reduced horizontal padding
      child: Text(
        title,
        softWrap: false,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF4A3C31),
        ),
      ),
    );
  }

  Widget _tableDataCell(String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10), // Reduced horizontal padding
      child: Text(
        value,
        softWrap: false,
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: const Color(0xFF8B735B),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

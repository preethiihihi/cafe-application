import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cafe_application/controllers/analytics_controller.dart';
import 'package:cafe_application/widgets/profit_line_chart.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final AnalyticsController controller = Get.put(AnalyticsController());

  @override
  void initState() {
    super.initState();
    // Initial data fetch happens in Controller's onInit.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        title: Text("Analytics", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
        backgroundColor: const Color(0xFFA68A73),
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ================= FILTERS SECTION =================
          _buildFilterSection(),

          // ================= CHART SECTION =================
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildProfitSummaryCard(),
                  const SizedBox(height: 24),
                  _buildChartCard(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Report Type Segmented Control
          _buildReportTypeSelector(),
          const SizedBox(height: 16),
          Row(
            children: [
              // Product Dropdown
              Expanded(
                child: Obx(() => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDFBF7),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE3D5CA)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: controller.selectedProductId.value,
                      isExpanded: true,
                      dropdownColor: Colors.white,
                      hint: Text("Select Product", style: GoogleFonts.poppins(fontSize: 12)),
                      items: controller.productSummaries.map((p) {
                        return DropdownMenuItem<int>(
                          value: p.id,
                          child: Text(p.productName, style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF4A3C31))),
                        );
                      }).toList(),
                      onChanged: (val) => val != null ? controller.setProduct(val) : null,
                    ),
                  ),
                )),
              ),
              
              // Year Selector (Only visible if Monthly is selected)
              Obx(() => AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: controller.selectedReportType.value == 'monthly'
                    ? Row(
                        children: [
                          const SizedBox(width: 12),
                          InkWell(
                            onTap: () => _selectYear(context),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFA68A73),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_today_rounded, size: 16, color: Colors.white),
                                  const SizedBox(width: 8),
                                  Text(
                                    "${controller.selectedYear.value}",
                                    style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReportTypeSelector() {
    return Obx(() {
      final isMonthly = controller.selectedReportType.value == 'monthly';
      return Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFF5EBE1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            _buildToggleItem("Monthly", isMonthly, () => controller.setReportType('monthly')),
            _buildToggleItem("Yearly", !isMonthly, () => controller.setReportType('yearly')),
          ],
        ),
      );
    });
  }

  Widget _buildToggleItem(String label, bool isActive, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isActive 
                ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))]
                : [],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              color: isActive ? const Color(0xFF4A3C31) : Colors.grey[600],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfitSummaryCard() {
    return Obx(() {
      final data = controller.chartData.value;
      if (controller.isLoadingChart.value) {
        return const Center(child: CircularProgressIndicator());
      }
      return Row(
        children: [
          _buildSummaryItem("Max Profit", "₹${data.maxProfit.toStringAsFixed(1)}", Icons.trending_up, Colors.green),
          const SizedBox(width: 12),
          _buildSummaryItem("Min Profit", "₹${data.minProfit.toStringAsFixed(1)}", Icons.trending_down, Colors.orange),
        ],
      );
    });
  }

  Widget _buildSummaryItem(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 8),
                Text(label, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[600], fontWeight: FontWeight.w500)),
              ],
            ),
            const SizedBox(height: 8),
            Text(value, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF4A3C31))),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() {
            final isMonthly = controller.selectedReportType.value == 'monthly';
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isMonthly ? Icons.calendar_view_month_rounded : Icons.insert_chart_outlined_rounded,
                      size: 20,
                      color: const Color(0xFFA68A73),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isMonthly ? "Monthly Profit Trend" : "Annual Performance",
                      style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF4A3C31)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  isMonthly 
                      ? "Performance overview for ${controller.selectedYear.value}" 
                      : "Growth comparison across recent years",
                  style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[500]),
                ),
              ],
            );
          }),
          const SizedBox(height: 30),
          SizedBox(
            height: 250,
            child: Obx(() {
              if (controller.isLoadingChart.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final data = controller.chartData.value;
              return ProfitLineChart(
                labels: data.labels,
                data: data.data,
              );
            }),
          ),
        ],
      ),
    );
  }

  void _selectYear(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Select Year", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: 300,
            height: 300,
            child: YearPicker(
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
              initialDate: DateTime(controller.selectedYear.value),
              selectedDate: DateTime(controller.selectedYear.value),
              onChanged: (DateTime dateTime) {
                controller.setYear(dateTime.year);
                Navigator.pop(context);
              },
            ),
          ),
        );
      },
    );
  }
}

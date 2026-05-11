import 'package:cafe_application/controllers/dashboard_controller.dart';
import 'package:cafe_application/screens/product_create_screen.dart';
import 'package:cafe_application/screens/product_list_screen.dart';
import 'package:cafe_application/screens/order_list_screen.dart';
import 'package:cafe_application/screens/analytics_screen.dart';
import 'package:cafe_application/screens/splash_screen.dart';
import 'package:cafe_application/screens/inventory_screen.dart';
import 'package:cafe_application/screens/expense_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Frozen Café', // [UPDATE]
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFA68A73),
          primary: const Color(0xFFA68A73),
          secondary: const Color(0xFFE3D5CA),
          surface: Colors.white,
          background: const Color(0xFFFDFBF7),
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme).apply(
          bodyColor: const Color(0xFF4A3C31),
          displayColor: const Color(0xFF4A3C31),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFFA68A73),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      initialRoute: '/splash', // [NEW]
      getPages: [
        GetPage(name: '/splash', page: () => const SplashScreen()),
        GetPage(name: '/home', page: () => const HomeScreen()),
      ],
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dashboard = Get.put(DashboardController());

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        title: const Text("Frozen Overview 🍩"), // [UPDATE]
      ),
      drawer: _buildDrawer(context),
      body: RefreshIndicator(
        onRefresh: () async => dashboard.fetchCurrentRangeData(),
        child: Column(
          children: [
            // ================= DATE PICKER SECTION =================
            _buildDatePicker(context, dashboard),

            // ================= MAIN CONTENT =================
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  Obx(() {
                    final data = dashboard.dashboardData.value;
                    if (dashboard.isLoading.value && data == null) {
                      return const Center(child: Padding(padding: EdgeInsets.all(60), child: CircularProgressIndicator()));
                    }
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: _buildMetricCard("Orders", "${data?.orderItemCount ?? 0}", Icons.shopping_bag, const Color(0xFFB08968))),
                            const SizedBox(width: 16),
                            Expanded(child: _buildMetricCard("Revenue", "₹${data?.totalAmount.toStringAsFixed(1) ?? '0'}", Icons.attach_money, const Color(0xFFA68A73))),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _buildMetricCard("Cost", "₹${data?.actualTotalAmount.toStringAsFixed(1) ?? '0'}", Icons.account_balance_wallet, const Color(0xFFBC9C82))),
                            const SizedBox(width: 16),
                            Expanded(child: _buildMetricCard("Profit", "₹${data?.profit.toStringAsFixed(1) ?? '0'}", Icons.trending_up, const Color(0xFFD4A373))),
                          ],
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Date Picker Widget ---
  Widget _buildDatePicker(BuildContext context, DashboardController dashboard) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Obx(() {
            final start = DateFormat('MMM d').format(dashboard.startDate.value);
            final end = DateFormat('MMM d, yyyy').format(dashboard.endDate.value);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Date Filter", style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
                Text("$start - $end", style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF4A3C31))),
              ],
            );
          }),
          ElevatedButton.icon(
            onPressed: () => _showCompactDatePicker(context, dashboard),
            icon: const Icon(Icons.calendar_today, size: 16),
            label: const Text("Change"),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              backgroundColor: const Color(0xFFF5EBE1),
              foregroundColor: const Color(0xFFA68A73),
              elevation: 0,
              textStyle: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // --- Compact Date Picker Dialog ---
  void _showCompactDatePicker(BuildContext context, DashboardController dashboard) {
    showDialog(
      context: context,
      builder: (context) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFFA68A73), // Dark Mocha
            onPrimary: Colors.white,
            primaryContainer: Color(0xFFE3D5CA), // Light Creamy Brown for Range Highlight
            onPrimaryContainer: Color(0xFF4A3C31), // Dark Brown text for Range
            onSurface: Color(0xFF4A3C31),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFA68A73)),
          ),
        ),
        child: Dialog(
          backgroundColor: Colors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Decorative Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFA68A73), Color(0xFFBC9C82)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.date_range_rounded, color: Colors.white, size: 32),
                    const SizedBox(height: 8),
                    Text(
                      "Select Your Range",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Calendar Content
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400, maxHeight: 450),
                child: DateRangePickerDialog(
                  initialDateRange: DateTimeRange(
                    start: dashboard.startDate.value,
                    end: dashboard.endDate.value,
                  ),
                  firstDate: DateTime(2023),
                  lastDate: DateTime.now(),
                ),
              ),
            ],
          ),
        ),
      ),
    ).then((picked) {
      if (picked is DateTimeRange) {
        dashboard.updateRange(picked.start, picked.end);
      }
    });
  }

  // --- Metric Card Helper ---
  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(height: 12),
          Text(value, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          Text(title, style: GoogleFonts.poppins(fontSize: 10, color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFFA68A73)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: ClipOval(
                        child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Frozen Café",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text("Admin Panel", style: GoogleFonts.poppins(color: Colors.white70)),
              ],
            ),
          ),
          ListTile(leading: const Icon(Icons.add_circle_outline), title: const Text("Create Item"), onTap: () => Get.to(() => const ProductCreateScreen())),
          ListTile(leading: const Icon(Icons.menu_book_rounded), title: const Text("Menu Management"), onTap: () => Get.to(() => const ProductScreen())),
          ListTile(leading: const Icon(Icons.shopping_cart_outlined), title: const Text("New Order"), onTap: () => Get.to(() => const ProductScreen(fromCart: true))),
          ListTile(leading: const Icon(Icons.history), title: const Text("Order History"), onTap: () => Get.to(() => const OrderListScreen())),
          const Divider(height: 1, color: Color(0xFFF5EBE1)),
          ListTile(leading: const Icon(Icons.receipt_long_outlined), title: const Text("Expenses"), onTap: () => Get.to(() => const ExpenseHistoryScreen())),
          const Divider(height: 1, color: Color(0xFFF5EBE1)),
          ListTile(leading: const Icon(Icons.bar_chart_rounded), title: const Text("Analytics"), onTap: () => Get.to(() => const AnalyticsScreen())),
        ],
      ),
    );
  }
}

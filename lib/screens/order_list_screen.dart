import 'package:cafe_application/widgets/order_detail_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cafe_application/controllers/order_controller.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  final OrderController orderController = Get.put(OrderController());
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // 🔄 Always refresh orders on page load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      orderController.fetchOrders(isRefresh: true);
    });
    
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent &&
          !orderController.isLoading.value) {
        orderController.fetchOrders();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        title: Text('Orders 📦', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFFA68A73),
        elevation: 0,
      ),

      body: Obx(() {
        if (orderController.isLoading.value && orderController.orders.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (orderController.orders.isEmpty) {
          return Center(
            child: Text(
              "No orders found",
              style: GoogleFonts.poppins(fontSize: 13),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            await orderController.fetchOrders(isRefresh: true);
          },
          color: const Color(0xFFA68A73),
          child: ListView.builder(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount:
                orderController.orders.length +
                (orderController.hasMoreData.value ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == orderController.orders.length) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return OrderDetailsCard(order: orderController.orders[index]);
            },
          ),
        );
      }),
    );
  }
}

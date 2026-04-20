import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:cafe_application/services/api_service.dart';

class CartItem {
  int productId;
  String? productName;
  double? productPrice;
  int qty;

  CartItem({
    required this.productId,
    this.productName,
    this.productPrice,
    required this.qty,
  });

  double get totalPrice => (productPrice ?? 0) * qty;
}

class CartController extends GetxController {
  var cartItems = <CartItem>[].obs;
  var isPlacingOrder = false.obs;
  var orderNumber = "".obs;

  @override
  void onInit() {
    super.onInit();
    // 🛡️ Cleanup stale items on init
    validateCart();
  }

  void validateCart() {
    cartItems.removeWhere((item) => item.productName == null || item.productPrice == null);
  }

  // 💰 CALCULATE TOTAL AMOUNT
  double get totalAmount {
    try {
      return cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
    } catch (e) {
      return 0.0;
    }
  }

  // ➕ ADD ITEM
  void addItem(int productId, String name, double price) {
    final index = cartItems.indexWhere((e) => e.productId == productId);

    if (index != -1) {
      cartItems[index].qty++;
    } else {
      cartItems.add(CartItem(
        productId: productId,
        productName: name,
        productPrice: price,
        qty: 1,
      ));
    }

    cartItems.refresh();
  }

  // ➖ REMOVE ITEM
  void removeItem(int productId) {
    final index = cartItems.indexWhere((e) => e.productId == productId);

    if (index == -1) return;

    if (cartItems[index].qty > 1) {
      cartItems[index].qty--;
    } else {
      cartItems.removeAt(index);
    }

    cartItems.refresh();
  }

  // 📝 SET QTY (For keyboard input)
  void setQty(int productId, String name, double price, int qty) {
    if (qty <= 0) {
      cartItems.removeWhere((e) => e.productId == productId);
    } else {
      final index = cartItems.indexWhere((e) => e.productId == productId);
      if (index != -1) {
        cartItems[index].qty = qty;
      } else {
        cartItems.add(CartItem(
          productId: productId,
          productName: name,
          productPrice: price,
          qty: qty,
        ));
      }
    }
    cartItems.refresh();
  }

  // 🔢 GET QTY
  int getQty(int productId) {
    final item = cartItems.firstWhereOrNull((e) => e.productId == productId);
    return item?.qty ?? 0;
  }

  // 🧹 CLEAR CART
  void clearCart() {
    cartItems.clear();
  }

  // 📦 CREATE ORDER API
  Future<bool> createOrder() async {
    try {
      isPlacingOrder(true);

      final body = {
        "orderId": orderNumber.value,
        "items": cartItems.map((e) => {"productId": e.productId, "qty": e.qty.toDouble()}).toList(),
      };

      final response = await ApiService().post(
        "/api/orders/createOrder",
        data: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        clearCart();
        orderNumber.value = ""; // Clear after success
        return true;
      }

      return false;
    } catch (e) {
      if (e is DioException) {
        print("ORDER ERROR RESPONSE: ${e.response?.data}");
        print("ORDER ERROR MSG: ${e.message}");
      } else {
        print("ORDER ERROR: $e");
      }
      return false;
    } finally {
      isPlacingOrder(false);
    }
  }
}

import 'dart:io';
import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'package:cafe_application/services/api_service.dart';

class ProductCreateController extends GetxController {
  final dio.Dio _dio = dio.Dio();

  var isLoading = false.obs;
  final ApiService api = ApiService();

  // ✅ IMAGE UPLOAD
  Future<String?> uploadImage(File file) async {
    try {
      String fileName = file.path.split('/').last;

      dio.FormData formData = dio.FormData.fromMap({
        "file": await dio.MultipartFile.fromFile(file.path, filename: fileName),
      });

      final response = await api.post("/api/images/upload", data: formData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data; // or response.data["url"]
      }
    } catch (e) {
      print("UPLOAD ERROR: $e");
    }
    return null;
  }

  // ✅ CREATE PRODUCT
  Future<bool> createProduct({
    required String name,
    required double price,
    required double cost,
    required String imageUrl,
  }) async {
    try {
      isLoading(true);

      final body = {
        "productName": name,
        "productPrice": price,
        "productActualMadePrice": cost,
        "productImage": imageUrl,
        "isActive": true,
      };

      final response = await api.post("/api/product/add", data: body);

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("CREATE PRODUCT ERROR: $e");
      return false;
    } finally {
      isLoading(false);
    }
  }

  // ✅ UPDATE PRODUCT
  Future<bool> updateProduct({
    required int id,
    required String name,
    required double price,
    required double cost,
    required String imageUrl,
    required bool isActive,
  }) async {
    try {
      isLoading(true);

      final body = {
        "id": id,
        "productName": name,
        "productPrice": price,
        "productActualMadePrice": cost,
        "productImage": imageUrl,
        "isActive": isActive,
      };

      final response = await api.put("/api/product/update", body);

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("UPDATE PRODUCT ERROR: $e");
      return false;
    } finally {
      isLoading(false);
    }
  }
}

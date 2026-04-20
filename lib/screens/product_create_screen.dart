import 'dart:io';
import 'package:cafe_application/controllers/product_create_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cafe_application/models/product_model.dart';

class ProductCreateScreen extends StatefulWidget {
  final bool isEdit;
  final Product? product;

  const ProductCreateScreen({super.key, this.isEdit = false, this.product});

  @override
  State<ProductCreateScreen> createState() => _ProductCreateScreenState();
}

class _ProductCreateScreenState extends State<ProductCreateScreen> {
  final nameController = TextEditingController();
  final sellingController = TextEditingController();
  final costController = TextEditingController();

  final ImagePicker picker = ImagePicker();
  final ProductCreateController controller = Get.put(ProductCreateController());

  File? selectedImage;
  String? existingImageUrl;
  bool isActive = true;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit && widget.product != null) {
      nameController.text = widget.product!.productName;
      sellingController.text = widget.product!.productPrice.toString();
      costController.text = widget.product!.productActualMadePrice.toString();
      existingImageUrl = widget.product!.productImage;
      isActive = widget.product!.isActive;
    }
  }

  // 📸 PICK IMAGE (no setState → use update)
  Future<void> pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      selectedImage = File(pickedFile.path);
      setState(() {}); // only for image preview (UI refresh needed)
    }
  }

  // 💾 SAVE PRODUCT (NO setState)
  Future<void> saveProduct() async {
    try {
      controller.isLoading(true);

      String? finalImageUrl;

      if (selectedImage != null) {
        finalImageUrl = await controller.uploadImage(selectedImage!);
      } else if (widget.isEdit) {
        finalImageUrl = existingImageUrl;
      }

      bool success;

      if (widget.isEdit && widget.product != null) {
        success = await controller.updateProduct(
          id: widget.product!.id,
          name: nameController.text.trim(),
          price: double.parse(sellingController.text),
          cost: double.parse(costController.text),
          imageUrl: finalImageUrl ?? "",
          isActive: isActive,
        );
      } else {
        success = await controller.createProduct(
          name: nameController.text.trim(),
          price: double.parse(sellingController.text),
          cost: double.parse(costController.text),
          imageUrl: finalImageUrl ?? "",
        );
      }

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEdit ? "Product Updated 🎉" : "Product Created 🎉",
            ),
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEdit
                  ? "Failed to update product"
                  : "Failed to create product",
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      controller.isLoading(false);
    }
  }

  // 🖼 IMAGE BUILDER
  Widget _buildImage() {
    if (selectedImage != null) {
      return Image.file(
        selectedImage!,
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
      );
    } else if (existingImageUrl != null && existingImageUrl!.isNotEmpty) {
      return Image.network(
        existingImageUrl!,
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
      );
    }

    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.add_a_photo, size: 48, color: Color(0xFFA68A73)),
          const SizedBox(height: 8),
          Text(
            "Upload Menu Image",
            style: GoogleFonts.poppins(
              color: const Color(0xFFA68A73),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        title: Text(
          widget.isEdit ? "Edit Product" : "Create Product",
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: const Color(0xFFA68A73),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🖼 IMAGE SECTION
            Column(
              children: [
                GestureDetector(
                  onTap: pickImage,
                  child: Container(
                    height: 220,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: const Color(0xFFE3D5CA),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: _buildImage(),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFFA68A73),
                      side: const BorderSide(color: Color(0xFFA68A73)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: pickImage,
                    icon: const Icon(Icons.image),
                    label: Text(
                      "Upload Image",
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            _buildTextField(nameController, "Item Name"),
            const SizedBox(height: 16),
            _buildTextField(sellingController, "Selling Price", isNumber: true),
            const SizedBox(height: 16),
            _buildTextField(costController, "Purchase Price", isNumber: true),
            const SizedBox(height: 16),

            // 🔥 ITEM STATUS TOGGLE
            if (widget.isEdit)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFDFBF7)),
                ),
                child: SwitchListTile(
                  title: Text(
                    "Active Menu Item",
                    style: GoogleFonts.poppins(
                      color: const Color(0xFFA68A73),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    "Toggle to hide item from POS",
                    style: GoogleFonts.poppins(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                  activeColor: const Color(0xFFA68A73),
                  value: isActive,
                  onChanged: (val) {
                    setState(() {
                      isActive = val;
                    });
                  },
                ),
              ),

            const SizedBox(height: 24),

            // 🔥 BUTTON WITH OBX
            Obx(() {
              return SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFFA68A73),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: controller.isLoading.value ? null : saveProduct,
                  child: controller.isLoading.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          widget.isEdit ? "Update Product" : "Save Product",
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    bool isNumber = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: const Color(0xFFA68A73)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFA68A73), width: 2),
        ),
      ),
      style: GoogleFonts.poppins(),
    );
  }
}

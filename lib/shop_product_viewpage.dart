import 'dart:io';
import 'package:flutter/material.dart';
import 'database.dart';

class ShopProductsPage extends StatefulWidget {
  final int shopId;

  const ShopProductsPage({super.key, required this.shopId});

  @override
  State<ShopProductsPage> createState() => _ShopProductsPageState();
}

class _ShopProductsPageState extends State<ShopProductsPage> {
  List<Map<String, dynamic>> products = [];

  /// LOAD PRODUCTS
  Future<void> loadProducts() async {
    final data = await DatabaseHelper.getProductsByShop(widget.shopId);

    setState(() {
      products = data;
    });
  }

  /// DELETE PRODUCT
  Future<void> deleteProduct(int id) async {
    await DatabaseHelper.deleteProduct(id);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Product Deleted")),
    );

    loadProducts();
  }

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Widget _productCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          /// IMAGE
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: item['image'] != null &&
                item['image'].toString().isNotEmpty &&
                File(item['image']).existsSync()
                ? Image.file(
              File(item['image']),
              width: 75,
              height: 75,
              fit: BoxFit.cover,
            )
                : Container(
              width: 75,
              height: 75,
              color: Colors.grey.shade200,
              child: const Icon(Icons.image, size: 40),
            ),
          ),

          const SizedBox(width: 12),

          /// DETAILS
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'] ?? '',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  "₹ ${item['price']}",
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          /// DELETE BUTTON
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Delete Product"),
                  content: const Text(
                      "Are you sure you want to delete this product?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        deleteProduct(item['productid']);
                      },
                      child: const Text("Delete"),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),

      appBar: AppBar(
        title: const Text("My Products"),
        centerTitle: true,
        backgroundColor: const Color(0xFF232F3E),
      ),

      body: products.isEmpty
          ? const Center(child: Text("No Products Found"))
          : ListView.builder(
        padding: const EdgeInsets.only(top: 10, bottom: 10),
        itemCount: products.length,
        itemBuilder: (_, i) {
          return _productCard(products[i]);
        },
      ),
    );
  }
}
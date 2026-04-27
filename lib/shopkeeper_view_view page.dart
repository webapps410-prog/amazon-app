import 'dart:io';
import 'package:flutter/material.dart';
import 'add_prodct.dart';
import 'database.dart';

class ShopHomePage extends StatefulWidget {
  final int shopId;

  const ShopHomePage({super.key, required this.shopId});

  @override
  State<ShopHomePage> createState() => _ShopHomePageState();
}

class _ShopHomePageState extends State<ShopHomePage> {
  List<Map<String, dynamic>> products = [];

  /// Load products
  Future<void> load() async {
    final data =
    await DatabaseHelper.getProductsByShop(widget.shopId);

    setState(() {
      products = data;
    });
  }

  /// Delete product
  Future<void> deleteProduct(int id) async {
    await DatabaseHelper.deleteProduct(id);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Product Deleted")),
    );

    load();
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  Widget _productCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Row(
        children: [
          /// IMAGE
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: item['image'] != null &&
                item['image'].toString().isNotEmpty
                ? Image.file(
              File(item['image']),
              width: 70,
              height: 70,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.broken_image, size: 50);
              },
            )
                : Container(
              width: 70,
              height: 70,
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
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),

          /// DELETE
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
        padding: const EdgeInsets.only(top: 10, bottom: 80),
        itemCount: products.length,
        itemBuilder: (_, i) {
          return _productCard(products[i]);
        },
      ),

      /// ADD PRODUCT
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFF08804),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddProductPage(shopId: widget.shopId),
            ),
          );

          load();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
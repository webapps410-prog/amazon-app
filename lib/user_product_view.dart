import 'dart:io';
import 'package:flutter/material.dart';
import 'database.dart';
import 'cart_page.dart';
import 'user_order.dart';

class ViewproductsPage extends StatefulWidget {
  final int userId;

  const ViewproductsPage({super.key, required this.userId});

  @override
  State<ViewproductsPage> createState() => _ViewproductsPageState();
}

class _ViewproductsPageState extends State<ViewproductsPage> {
  List<Map<String, dynamic>> products = [];

  Future<void> load() async {
    final data = await DatabaseHelper.getProducts();
    setState(() => products = data);
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> addToCart(Map<String, dynamic> item) async {
    try {
      await DatabaseHelper.addToCart({
        "userId": widget.userId,
        "productId": item['productid'],
        "shopId": item['shopId'],
        "name": item['name'],
        "price": item['price'],
        "quantity": 1,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${item['name']} added to cart")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Cart error: $e")),
      );
    }
  }

  Future<void> buyNow(Map<String, dynamic> item) async {
    try {
      await DatabaseHelper.insertOrder({
        "userId": widget.userId,
        "shopId": item['shopId'],
        "productId": item['productid'],
        "product_name": item['name'],
        "price": item['price'],
        "quantity": 1,
        "status": "Pending",
      });

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OrderPage(userId: widget.userId),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Order error: $e")),
      );
    }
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
          )
        ],
      ),
      child: Row(
        children: [
          /// IMAGE
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: (item['image'] != null &&
                File(item['image']).existsSync())
                ? Image.file(
              File(item['image']),
              width: 80,
              height: 80,
              fit: BoxFit.cover,
            )
                : Container(
              width: 80,
              height: 80,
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
                  item['name'] ?? "No name",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 6),

                Text(
                  "₹ ${item['price'] ?? 0}",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 10),

                /// ACTION BUTTONS
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 34,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF0C14B),
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () => addToCart(item),
                          child: const Text(
                            "Add to Cart",
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: SizedBox(
                        height: 34,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF9900),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () => buyNow(item),
                          child: const Text(
                            "Buy Now",
                            style: TextStyle(fontSize: 12),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),

      appBar: AppBar(
        title: const Text("All Products"),
        backgroundColor: const Color(0xFF232F3E),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CartPage(userId: widget.userId),
                ),
              );
            },
          )
        ],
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
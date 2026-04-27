import 'package:flutter/material.dart';
import 'database.dart';

class ShopOrdersPage extends StatefulWidget {
  final int shopId;

  const ShopOrdersPage({super.key, required this.shopId});

  @override
  State<ShopOrdersPage> createState() => _ShopOrdersPageState();
}

class _ShopOrdersPageState extends State<ShopOrdersPage> {
  List<Map<String, dynamic>> orders = [];

  Future load() async {
    orders = await DatabaseHelper.getOrdersByShop(widget.shopId);
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  void updateStatus(int orderId, String status) async {
    await DatabaseHelper.updateOrderStatus(orderId, status);
    load();
  }

  Color _statusColor(String status) {
    switch (status) {
      case "Pending":
        return Colors.orange;
      case "Shipped":
        return Colors.blue;
      case "Delivered":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Widget _orderCard(Map<String, dynamic> o) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Product name
          Text(
            o['product_name'],
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          /// Price
          Text(
            "₹${o['price']}",
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 10),

          /// Status + Dropdown
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _statusColor(o['status']).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  o['status'],
                  style: TextStyle(
                    color: _statusColor(o['status']),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              DropdownButton<String>(
                value: o['status'],
                underline: const SizedBox(),
                items: ["Pending", "Shipped", "Delivered"]
                    .map(
                      (s) => DropdownMenuItem(
                    value: s,
                    child: Text(s),
                  ),
                )
                    .toList(),
                onChanged: (value) {
                  updateStatus(o['orderid'], value!);
                },
              ),
            ],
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
        title: const Text("Customer Orders"),
        centerTitle: true,
        backgroundColor: const Color(0xFF232F3E),
      ),

      body: Column(
        children: [
          /// ===== HEADER =====
          Container(
            height: 150,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF232F3E), Color(0xFF131A22)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long, color: Colors.white, size: 50),
                  SizedBox(height: 8),
                  Text(
                    "Order Management",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          /// ===== ORDERS LIST =====
          Expanded(
            child: orders.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              itemBuilder: (_, i) {
                return _orderCard(orders[i]);
              },
            ),
          ),
        ],
      ),
    );
  }
}
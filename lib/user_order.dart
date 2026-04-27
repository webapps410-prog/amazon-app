import 'package:flutter/material.dart';
import 'database.dart';

class OrderPage extends StatefulWidget {
  final int userId;

  const OrderPage({super.key, required this.userId});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  List<Map<String, dynamic>> orders = [];

  Future<void> loadOrders() async {
    final data = await DatabaseHelper.getOrdersByUser(widget.userId);

    setState(() {
      orders = data;
    });
  }

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    loadOrders();
  }

  String getStatus(String status) {
    switch (status) {
      case "Pending":
        return "🟡 Pending";
      case "Shipped":
        return "🔵 Shipped";
      case "Delivered":
        return "🟢 Delivered";
      default:
        return "⚪ Unknown";
    }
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
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
            o['product_name'] ?? "No Product",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          /// Price
          Text(
            "₹${o['price'] ?? 0}",
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 10),

          /// Status badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: _statusColor(o['status'] ?? "")
                  .withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              getStatus(o['status'] ?? ""),
              style: TextStyle(
                color: _statusColor(o['status'] ?? ""),
                fontWeight: FontWeight.bold,
              ),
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
        title: const Text("My Orders"),
        centerTitle: true,
        backgroundColor: const Color(0xFF232F3E),
      ),

      body: orders.isEmpty
          ? const Center(child: Text("No Orders Yet"))
          : ListView.builder(
        padding: const EdgeInsets.only(top: 10, bottom: 10),
        itemCount: orders.length,
        itemBuilder: (_, i) {
          return _orderCard(orders[i]);
        },
      ),
    );
  }
}
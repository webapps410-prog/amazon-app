import 'package:amazon/profile_shop_view.dart';
import 'package:flutter/material.dart';
import 'add_prodct.dart';
import 'shop_product_viewpage.dart';
import 'shop_order.dart';

class ShopHomePage extends StatelessWidget {
  final int shopId;

  const ShopHomePage({super.key, required this.shopId});

  Widget _dashboardCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),

      appBar: AppBar(
        title: const Text("Shop Dashboard"),
        centerTitle: true,
        backgroundColor: const Color(0xFF232F3E),
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            /// ===== HEADER =====
            Container(
              height: 180,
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
                    Icon(Icons.store, color: Colors.white, size: 60),
                    SizedBox(height: 10),
                    Text(
                      "Amazon Style Dashboard",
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

            const SizedBox(height: 20),

            /// ===== MENU =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [

                  _dashboardCard(
                    icon: Icons.add_box,
                    title: "Add Product",
                    subtitle: "Create new product listing",
                    color: Colors.green,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddProductPage(shopId: shopId),
                        ),
                      );
                    },
                  ),

                  _dashboardCard(
                    icon: Icons.inventory_2,
                    title: "My Products",
                    subtitle: "Manage your inventory",
                    color: Colors.blue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ShopProductsPage(shopId: shopId),
                        ),
                      );
                    },
                  ),

                  _dashboardCard(
                    icon: Icons.receipt_long,
                    title: "Customer Orders",
                    subtitle: "Track all orders",
                    color: Colors.orange,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ShopOrdersPage(shopId: shopId),
                        ),
                      );
                    },
                  ),

                  _dashboardCard(
                    icon: Icons.person,
                    title: "Shop Profile",
                    subtitle: "View and edit profile",
                    color: Colors.purple,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ShopProfilePage(shopId: shopId),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
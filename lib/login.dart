import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'database.dart';
import 'user_register.dart';
import 'shop_register.dart';
import 'user_home_page.dart';
import 'shop_home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final username = TextEditingController();
  final password = TextEditingController();

  /// ================= USER LOGIN =================
  Future<void> loginUser() async {
    final user = await DatabaseHelper.loginUser(
      username.text.trim(),
      password.text.trim(),
    );

    if (user != null) {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setInt('userId', user['userid']);
      await prefs.setString('role', 'user');

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => UserHomePage(userId: user['userid']),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid User Login")),
      );
    }
  }

  /// ================= SHOP LOGIN =================
  Future<void> loginShop() async {
    final shop = await DatabaseHelper.loginShop(
      username.text.trim(),
      password.text.trim(),
    );

    if (shop != null) {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setInt('shopId', shop['shopid']);
      await prefs.setString('role', 'shop');

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ShopHomePage(shopId: shop['shopid']),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid Shop Login")),
      );
    }
  }

  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.grey.shade100,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _button(String text, Color color, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 3,
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),

      body: SingleChildScrollView(
        child: Column(
          children: [
            /// ===== Top Gradient Header =====
            Container(
              height: 220,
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
                child: Text(
                  "Welcome Back",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            /// ===== Login Card =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: username,
                      decoration: _inputStyle("Username", Icons.person),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: password,
                      obscureText: true,
                      decoration: _inputStyle("Password", Icons.lock),
                    ),

                    const SizedBox(height: 25),

                    _button("Login as User", const Color(0xFF146EB4), loginUser),
                    const SizedBox(height: 10),
                    _button("Login as Shop", const Color(0xFFF08804), loginShop),

                    const SizedBox(height: 20),

                    const Divider(),

                    const SizedBox(height: 10),

                    /// Register Buttons
                    _button(
                      "Create User Account",
                      Colors.green,
                          () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const UserRegister(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 10),

                    _button(
                      "Create Shop Account",
                      Colors.deepPurple,
                          () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ShopRegister(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
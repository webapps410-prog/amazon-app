import 'package:flutter/material.dart';
import 'database.dart';
import 'shop_home_page.dart';

class ShopRegister extends StatefulWidget {
  const ShopRegister({super.key});

  @override
  State<ShopRegister> createState() => _ShopRegisterState();
}

class _ShopRegisterState extends State<ShopRegister> {
  final name = TextEditingController();
  final username = TextEditingController();
  final password = TextEditingController();
  final location = TextEditingController();

  Future register() async {
    try {
      if (name.text.isEmpty ||
          username.text.isEmpty ||
          password.text.isEmpty ||
          location.text.isEmpty) {
        throw "Fill all fields";
      }

      int id = await DatabaseHelper.insertShop({
        'name': name.text.trim(),
        'username': username.text.trim(),
        'password': password.text.trim(),
        'location': location.text.trim(),
      });

      if (id <= 0) {
        throw "Registration failed";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Shop Registered Successfully")),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ShopHomePage(shopId: id),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.grey.shade100,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _button() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: register,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF08804),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 3,
        ),
        child: const Text(
          "Create Shop Account",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),

      appBar: AppBar(
        title: const Text("Shop Register"),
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
                      "Create Your Shop",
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

            /// ===== FORM CARD =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: name,
                      decoration: _inputStyle("Shop Name", Icons.store),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: username,
                      decoration: _inputStyle("Username", Icons.person),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: password,
                      obscureText: true,
                      decoration: _inputStyle("Password", Icons.lock),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: location,
                      decoration:
                      _inputStyle("Location", Icons.location_on),
                    ),

                    const SizedBox(height: 20),

                    _button(),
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
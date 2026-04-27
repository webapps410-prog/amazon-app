import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'database.dart';

class UserProfilePage extends StatefulWidget {
  final int userId;

  const UserProfilePage({super.key, required this.userId});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  Map<String, dynamic>? user;

  Future<void> loadUser() async {
    final data = await DatabaseHelper.getUserById(widget.userId);

    setState(() {
      user = data;
    });
  }

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  /// ✅ PICK IMAGE
  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked == null) return;

    await DatabaseHelper.updateUserImage(widget.userId, picked.path);

    // reload from DB instead of editing object
    await loadUser();
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF146EB4)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                    const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget profileAvatar() {
    final imagePath = user?['image'];

    return Stack(
      children: [
        CircleAvatar(
          radius: 45,
          backgroundColor: Colors.white,
          backgroundImage: (imagePath != null &&
              imagePath.toString().isNotEmpty &&
              File(imagePath).existsSync())
              ? FileImage(File(imagePath))
              : null,
          child: (imagePath == null ||
              imagePath.toString().isEmpty ||
              !File(imagePath).existsSync())
              ? const Icon(Icons.person,
              size: 45, color: Color(0xFF232F3E))
              : null,
        ),

        /// EDIT BUTTON
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: pickImage,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFF146EB4),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.edit,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),

      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: const Color(0xFF232F3E),
      ),

      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Column(
          children: [
            /// HEADER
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
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    profileAvatar(),
                    const SizedBox(height: 10),
                    const Text(
                      "Account Details",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// INFO CARD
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
                    _infoTile(Icons.person, "Name",
                        "${user!['name'] ?? ''}"),
                    _infoTile(Icons.account_circle, "Username",
                        "${user!['username'] ?? ''}"),
                    _infoTile(Icons.phone, "Phone",
                        "${user!['phone'] ?? ''}"),
                    _infoTile(Icons.location_on, "Place",
                        "${user!['place'] ?? ''}"),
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
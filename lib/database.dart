import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? _db;

  static Future<Database> getDB() async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'app.db');

    return openDatabase(
      path,
      version: 13 ,

      onCreate: (db, version) async {
        await _createTables(db);
      },

      // ⚠️ Safe reset (kept same logic, but cleaner execution)
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute("DROP TABLE IF EXISTS users");
        await db.execute("DROP TABLE IF EXISTS shops");
        await db.execute("DROP TABLE IF EXISTS products");
        await db.execute("DROP TABLE IF EXISTS cart");
        await db.execute("DROP TABLE IF EXISTS orders");

        await _createTables(db);
      },
    );
  }

  // ================= TABLES =================
  static Future<void> _createTables(Database db) async {

    await db.execute('''
      CREATE TABLE users(
        userid INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        username TEXT UNIQUE,
        password TEXT NOT NULL,
        phone TEXT,
        place TEXT,
        image TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE shops(
        shopid INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        username TEXT UNIQUE,
        password TEXT NOT NULL,
        location TEXT,
        image TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE products(
        productid INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price INTEGER NOT NULL,
        shopId INTEGER NOT NULL,
        image TEXT,
        description TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE cart(
        cartid INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER,
        productId INTEGER,
        shopId INTEGER,
        name TEXT,
        price INTEGER,
        quantity INTEGER,
        image TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE orders(
        orderid INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER,
        shopId INTEGER,
        productId INTEGER,
        product_name TEXT,
        price INTEGER,
        quantity INTEGER,
        status TEXT DEFAULT 'Pending',
        image TEXT
      )
    ''');
  }

  // ================= USERS =================
  static Future<int> insertUser(Map<String, dynamic> data) async {
    final db = await getDB();
    return db.insert('users', data);
  }

  static Future<Map<String, dynamic>?> loginUser(String u, String p) async {
    final db = await getDB();
    final res = await db.query(
      'users',
      where: 'username=? AND password=?',
      whereArgs: [u, p],
    );
    return res.isNotEmpty ? res.first : null;
  }

  static Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await getDB();
    final res = await db.query(
      'users',
      where: 'userid=?',
      whereArgs: [id],
    );
    return res.isNotEmpty ? res.first : null;
  }

  static Future<int> updateUserImage(int userId, String path) async {
    final db = await getDB();
    return db.update(
      'users',
      {'image': path},
      where: 'userid=?',
      whereArgs: [userId],
    );
  }

  // ================= SHOPS =================
  static Future<int> insertShop(Map<String, dynamic> data) async {
    final db = await getDB();
    return db.insert('shops', data);
  }

  static Future<Map<String, dynamic>?> loginShop(String u, String p) async {
    final db = await getDB();
    final res = await db.query(
      'shops',
      where: 'username=? AND password=?',
      whereArgs: [u, p],
    );
    return res.isNotEmpty ? res.first : null;
  }

  static Future<Map<String, dynamic>?> getShopById(int id) async {
    final db = await getDB();
    final res = await db.query(
      'shops',
      where: 'shopid=?',
      whereArgs: [id],
    );
    return res.isNotEmpty ? res.first : null;
  }

  // ================= PRODUCTS =================
  static Future<int> insertProduct(Map<String, dynamic> data) async {
    final db = await getDB();
    return db.insert('products', data);
  }

  static Future<List<Map<String, dynamic>>> getProducts() async {
    final db = await getDB();
    return db.query('products');
  }

  static Future<List<Map<String, dynamic>>> getProductsByShop(int id) async {
    final db = await getDB();
    return db.query(
      'products',
      where: 'shopId=?',
      whereArgs: [id],
    );
  }

  static Future<int> deleteProduct(int id) async {
    final db = await getDB();
    return db.delete(
      'products',
      where: 'productid=?',
      whereArgs: [id],
    );
  }

  // ================= CART =================
  static Future<int> addToCart(Map<String, dynamic> data) async {
    final db = await getDB();
    return db.insert('cart', data);
  }

  static Future<List<Map<String, dynamic>>> getCart(int userId) async {
    final db = await getDB();
    return db.query(
      'cart',
      where: 'userId=?',
      whereArgs: [userId],
    );
  }

  static Future<int> removeFromCart(int id) async {
    final db = await getDB();
    return db.delete(
      'cart',
      where: 'cartid=?',
      whereArgs: [id],
    );
  }

  static Future<int> clearCart(int userId) async {
    final db = await getDB();
    return db.delete(
      'cart',
      where: 'userId=?',
      whereArgs: [userId],
    );
  }

  // ================= ORDERS =================
  static Future<int> insertOrder(Map<String, dynamic> data) async {
    final db = await getDB();
    return db.insert('orders', data);
  }

  static Future<List<Map<String, dynamic>>> getOrdersByUser(int id) async {
    final db = await getDB();
    return db.query(
      'orders',
      where: 'userId=?',
      whereArgs: [id],
    );
  }

  static Future<List<Map<String, dynamic>>> getOrdersByShop(int id) async {
    final db = await getDB();
    return db.query(
      'orders',
      where: 'shopId=?',
      whereArgs: [id],
    );
  }

  static Future<int> updateOrderStatus(int id, String status) async {
    final db = await getDB();
    return db.update(
      'orders',
      {'status': status},
      where: 'orderid=?',
      whereArgs: [id],
    );
  }
}
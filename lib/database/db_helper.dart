import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../model/product.dart';

class DBHelper {
  static Database? _database;
  // الحساب الحالي يظل محفوظ أثناء التنقل بين الصفحات
  static Map<String, dynamic>? currentUser;

  // بيانات الأدمن
  static const String adminUsername = 'admin';
  static const String adminPassword = 'Rolex@123';

  // تسجيل دخول الأدمن
  static Future<Map<String, dynamic>?> loginAdmin(
    String username,
    String password,
  ) async {
    if (username == adminUsername && password == adminPassword) {
      currentUser = {'id': 0, 'name': 'Administrator', 'role': 'admin'};

      return currentUser;
    }

    return null;
  }

  // تسجيل مستخدم بالاسم الكامل وكلمة المرور
  static Future<int> registerUser(String fullName, String password) async {
    final db = await database;

    final existing = await db.query(
      'users',
      where: 'name = ?',
      whereArgs: [fullName],
    );

    if (existing.isNotEmpty) {
      return 0;
    }

    return db.insert('users', {
      'name': fullName,
      'email': fullName,
      'password': password,
    });
  }

  // دخول المستخدم بالاسم الكامل وكلمة المرور
  static Future<Map<String, dynamic>?> loginUser(
    String fullName,
    String password,
  ) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'name = ? AND password = ?',
      whereArgs: [fullName, password],
    );

    if (result.isEmpty) {
      return null;
    }

    currentUser = {...result.first, 'role': 'user'};

    return currentUser;
  }

  // تسجيل الخروج
  static void logout() {
    currentUser = null;
  }

  static Future<Database> get database async {
    if (_database != null) return _database!;

    final path = join(await getDatabasesPath(), 'rolex.db');

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL
      )
    ''');

        await db.execute('''
      CREATE TABLE products(
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        price REAL NOT NULL,
        image TEXT,
        category TEXT
      )
    ''');

        await db.execute('''
      CREATE TABLE cart(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productId INTEGER UNIQUE,
        quantity INTEGER NOT NULL
      )
    ''');

        await db.execute('''
      CREATE TABLE favorites(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productId INTEGER UNIQUE
      )
    ''');

        await db.execute('''
      CREATE TABLE orders(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        total REAL,
        date TEXT
      )
    ''');

        await db.execute('''
      CREATE TABLE order_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        orderId INTEGER,
        productId INTEGER,
        quantity INTEGER,
        price REAL
      )
    ''');
      },
    );

    return _database!;
  }

  static Future<void> insertProducts(List<Product> products) async {
    final db = await database;

    for (final product in products) {
      await db.insert(
        'products',
        product.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  static Future<List<Product>> getProducts() async {
    final db = await database;
    final data = await db.query('products');

    return data.map((e) => Product.fromMap(e)).toList();
  }

  static Future<int> register(
    String name,
    String email,
    String password,
  ) async {
    final db = await database;

    return db.insert('users', {
      'name': name,
      'email': email,
      'password': password,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  static Future<Map<String, dynamic>?> login(
    String email,
    String password,
  ) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    return result.isEmpty ? null : result.first;
  }

  static Future<void> addToCart(Product product) async {
    final db = await database;

    final result = await db.query(
      'cart',
      where: 'productId = ?',
      whereArgs: [product.id],
    );

    if (result.isNotEmpty) {
      final quantity = (result.first['quantity'] as int) + 1;

      await db.update(
        'cart',
        {'quantity': quantity},
        where: 'productId = ?',
        whereArgs: [product.id],
      );
    } else {
      await db.insert('cart', {'productId': product.id, 'quantity': 1});
    }
  }

  static Future<List<Map<String, dynamic>>> getCart() async {
    final db = await database;

    return db.rawQuery('''
  SELECT cart.id, cart.productId, cart.quantity,
  products.name, products.price, products.image
  FROM cart
  INNER JOIN products ON cart.productId = products.id
''');
  }

  static Future<void> updateQuantity(int id, int quantity) async {
    final db = await database;

    if (quantity <= 0) {
      await db.delete('cart', where: 'id = ?', whereArgs: [id]);
    } else {
      await db.update(
        'cart',
        {'quantity': quantity},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  static Future<void> addFavorite(Product product) async {
    final db = await database;

    await db.insert('favorites', {
      'productId': product.id,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  static Future<List<Product>> getFavorites() async {
    final db = await database;

    final data = await db.rawQuery('''
  SELECT products.* FROM products
  INNER JOIN favorites ON products.id = favorites.productId
''');

    return data.map((e) => Product.fromMap(e)).toList();
  }

  static Future<void> removeFavorite(int productId) async {
    final db = await database;

    await db.delete(
      'favorites',
      where: 'productId = ?',
      whereArgs: [productId],
    );
  }

  static Future<void> checkout() async {
    final db = await database;
    final cart = await getCart();

    if (cart.isEmpty) return;

    double total = 0;

    for (final item in cart) {
      total += (item['price'] as num).toDouble() * (item['quantity'] as int);
    }

    final orderId = await db.insert('orders', {
      'total': total,
      'date': DateTime.now().toString(),
    });

    for (final item in cart) {
      await db.insert('order_items', {
        'orderId': orderId,
        'productId': item['productId'],
        'quantity': item['quantity'],
        'price': item['price'],
      });
    }

    await db.delete('cart');
  }

  static Future<List<Map<String, dynamic>>> getOrders() async {
    final db = await database;
    return db.query('orders', orderBy: 'id DESC');
  }
}

import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../main.dart';
import '../model/product.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String userName = 'Guest';
  String userRole = 'user';

  bool loggedIn = false;
  bool isRegister = false;
  bool isAdminLogin = false;

  @override
  void initState() {
    super.initState();

    final savedUser = DBHelper.currentUser;

    if (savedUser != null) {
      loggedIn = true;
      userName = savedUser['name']?.toString() ?? 'User';
      userRole = savedUser['role']?.toString() ?? 'user';
    }
  }

  Future<void> login() async {
    Map<String, dynamic>? user;

    if (isAdminLogin) {
      user = await DBHelper.loginAdmin(
        emailController.text.trim(),
        passwordController.text,
      );
    } else {
      user = await DBHelper.loginUser(
        emailController.text.trim(),
        passwordController.text,
      );
    }

    if (!mounted) return;

    if (user != null) {
      setState(() {
        loggedIn = true;
        userName = user!['name']?.toString() ?? 'User';
        userRole = user['role']?.toString() ?? 'user';
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Login successful')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid username or password')),
      );
    }
  }

  Future<void> register() async {
    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    final fullName =
        '${nameController.text.trim()} ${emailController.text.trim()}';

    final result = await DBHelper.registerUser(
      fullName,
      passwordController.text,
    );

    if (!mounted) return;

    if (result > 0) {
      final user = await DBHelper.loginUser(fullName, passwordController.text);

      if (!mounted) return;

      setState(() {
        loggedIn = true;
        userName = user?['name']?.toString() ?? fullName;
        userRole = 'user';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account created successfully')),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Username already exists')));
    }
  }

  // إضافة أو تعديل منتج
  Future<Product?> showProductDialog({Product? product}) async {
    final nameController = TextEditingController(text: product?.name ?? '');

    final descriptionController = TextEditingController(
      text: product?.description ?? '',
    );

    final priceController = TextEditingController(
      text: product?.price.toString() ?? '',
    );

    final imageController = TextEditingController(text: product?.image ?? '');

    final categoryController = TextEditingController(
      text: product?.category ?? '',
    );

    return showDialog<Product>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(product == null ? 'ADD PRODUCT' : 'EDIT PRODUCT'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Product Name'),
                ),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Price'),
                ),
                TextField(
                  controller: imageController,
                  decoration: const InputDecoration(labelText: 'Image Path'),
                ),
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: caramel,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final name = nameController.text.trim();
                final price = double.tryParse(priceController.text.trim());

                if (name.isEmpty || price == null || price <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Please enter a product name and valid price',
                      ),
                    ),
                  );
                  return;
                }

                final newProduct = Product(
                  id: product?.id ?? DateTime.now().millisecondsSinceEpoch,
                  name: name,
                  description: descriptionController.text.trim(),
                  price: price,
                  image: imageController.text.trim(),
                  category: categoryController.text.trim(),
                );

                Navigator.pop(dialogContext, newProduct);
              },
              child: const Text('SAVE'),
            ),
          ],
        );
      },
    );
  }

  // عرض المنتجات وتعديلها
  Future<void> manageProducts() async {
    List<Product> products = await DBHelper.getProducts();

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return SizedBox(
              height: MediaQuery.of(sheetContext).size.height * 0.75,
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'MANAGE PRODUCTS',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: caramel,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      final result = await showProductDialog();

                      if (result != null) {
                        await DBHelper.insertProducts([result]);

                        products = await DBHelper.getProducts();

                        setSheetState(() {});

                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Product added successfully'),
                            ),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('ADD PRODUCT'),
                  ),
                  Expanded(
                    child: products.isEmpty
                        ? const Center(child: Text('No products found'))
                        : ListView.builder(
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              final product = products[index];

                              return ListTile(
                                leading: const Icon(
                                  Icons.watch,
                                  color: caramel,
                                ),
                                title: Text(product.name),
                                subtitle: Text('\$${product.price}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.edit, color: caramel),
                                  onPressed: () async {
                                    final result = await showProductDialog(
                                      product: product,
                                    );

                                    if (result != null) {
                                      await DBHelper.insertProducts([result]);

                                      products = await DBHelper.getProducts();

                                      setSheetState(() {});

                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Product updated successfully',
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // السلة
  Future<void> showCart() async {
    final cart = List<Map<String, dynamic>>.from(await DBHelper.getCart());

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            double total = 0;

            for (final item in cart) {
              total +=
                  (item['price'] as num).toDouble() * (item['quantity'] as int);
            }

            return SizedBox(
              height: MediaQuery.of(sheetContext).size.height * 0.75,
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'SHOPPING CART',
                      style: TextStyle(
                        fontSize: 24,
                        color: dark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: cart.isEmpty
                        ? const Center(child: Text('Your cart is empty'))
                        : ListView.builder(
                            itemCount: cart.length,
                            itemBuilder: (context, index) {
                              final item = cart[index];

                              return ListTile(
                                title: Text(item['name'].toString()),
                                subtitle: Text(
                                  '\$${item['price']} × ${item['quantity']}',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove),
                                      onPressed: () async {
                                        final quantity =
                                            (item['quantity'] as int) - 1;

                                        await DBHelper.updateQuantity(
                                          item['id'] as int,
                                          quantity,
                                        );

                                        if (quantity <= 0) {
                                          cart.removeAt(index);
                                        } else {
                                          item['quantity'] = quantity;
                                        }

                                        setSheetState(() {});
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add),
                                      onPressed: () async {
                                        final quantity =
                                            (item['quantity'] as int) + 1;

                                        await DBHelper.updateQuantity(
                                          item['id'] as int,
                                          quantity,
                                        );

                                        item['quantity'] = quantity;

                                        setSheetState(() {});
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  Text(
                    'Total: \$${total.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: cart.isEmpty
                        ? null
                        : () async {
                            await DBHelper.checkout();

                            if (!sheetContext.mounted) return;

                            Navigator.pop(sheetContext);

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Order completed successfully'),
                              ),
                            );
                          },
                    child: const Text('CHECKOUT'),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // الطلبات
  Future<void> showOrders() async {
    final orders = await DBHelper.getOrders();

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return ListView(
          children: [
            const ListTile(
              title: Text('MY ORDERS', style: TextStyle(fontSize: 24)),
            ),
            ...orders.map(
              (order) => ListTile(
                leading: const Icon(Icons.shopping_bag),
                title: Text('Order #${order['id']}'),
                subtitle: Text(order['date'].toString()),
                trailing: Text('\$${order['total']}'),
              ),
            ),
            if (orders.isEmpty) const ListTile(title: Text('No orders yet')),
          ],
        );
      },
    );
  }

  // المفضلة
  Future<void> showFavorites() async {
    final List<Product> favorites = await DBHelper.getFavorites();

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return ListView(
              children: [
                const ListTile(
                  title: Text('MY FAVORITES', style: TextStyle(fontSize: 24)),
                ),
                ...favorites.map(
                  (Product product) => ListTile(
                    title: Text(product.name),
                    subtitle: Text('\$${product.price}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () async {
                        await DBHelper.removeFavorite(product.id);

                        setSheetState(() {
                          favorites.remove(product);
                        });
                      },
                    ),
                  ),
                ),
                if (favorites.isEmpty)
                  const ListTile(title: Text('No favorites yet')),
              ],
            );
          },
        );
      },
    );
  }

  // حاسبة السعر
  void showCalculator() {
    final priceController = TextEditingController();
    double total = 0;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('PRICE CALCULATOR'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Watch Price',
                      prefixText: '\$',
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Total with 10% tax: \$${total.toStringAsFixed(2)}'),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    final price = double.tryParse(priceController.text) ?? 0;

                    setDialogState(() {
                      total = price * 1.10;
                    });
                  },
                  child: const Text('CALCULATE'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('CLOSE'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // دليل المقاسات
  void showSizeGuide() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('WATCH SIZE GUIDE'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Small Wrist: 28 - 34 mm'),
              SizedBox(height: 10),
              Text('Medium Wrist: 36 - 40 mm'),
              SizedBox(height: 10),
              Text('Large Wrist: 41 - 44 mm'),
              SizedBox(height: 10),
              Text('Extra Large Wrist: 45 - 50 mm'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('CLOSE'),
            ),
          ],
        );
      },
    );
  }

  // حول التطبيق
  void showAbout() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('ABOUT ROLEX'),
          content: const Text(
            'Rolex is a luxury watch brand known for elegance, '
            'precision, quality and timeless design.\n\n'
            'This application allows users to explore collections, '
            'manage favorites, shopping carts and orders.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('CLOSE'),
            ),
          ],
        );
      },
    );
  }

  // تسجيل الخروج
  void logout() {
    DBHelper.logout();

    setState(() {
      loggedIn = false;
      userName = 'Guest';
      userRole = 'user';

      emailController.clear();
      passwordController.clear();
      nameController.clear();

      isRegister = false;
      isAdminLogin = false;
    });
  }

  Widget buildButton(String title, IconData icon, VoidCallback onPressed) {
    return Card(
      color: cream,
      child: ListTile(
        leading: Icon(icon, color: caramel),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onPressed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: dark,
        foregroundColor: cream,
        title: const Text('ROLEX ACCOUNT'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: loggedIn
            ? Column(
                children: [
                  const Icon(Icons.account_circle, size: 100, color: caramel),
                  Text(
                    'Welcome, $userName',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    userRole == 'admin' ? 'ADMIN ACCOUNT' : 'USER ACCOUNT',
                    style: const TextStyle(
                      color: caramel,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 25),

                  if (userRole == 'admin')
                    buildButton(
                      'Admin Dashboard',
                      Icons.admin_panel_settings,
                      showAbout,
                    ),

                  // الأزرار الجديدة للأدمن فقط
                  if (userRole == 'admin')
                    buildButton('Add Product', Icons.add_box, () async {
                      final product = await showProductDialog();

                      if (product != null) {
                        await DBHelper.insertProducts([product]);

                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Product added successfully'),
                            ),
                          );
                        }
                      }
                    }),

                  if (userRole == 'admin')
                    buildButton('Manage Products', Icons.edit, manageProducts),

                  buildButton('Shopping Cart', Icons.shopping_cart, showCart),
                  buildButton('My Orders', Icons.shopping_bag, showOrders),
                  buildButton('My Favorites', Icons.favorite, showFavorites),
                  buildButton(
                    'Price Calculator',
                    Icons.calculate,
                    showCalculator,
                  ),
                  buildButton('Watch Size Guide', Icons.watch, showSizeGuide),
                  buildButton('About Rolex', Icons.info, showAbout),

                  const SizedBox(height: 20),

                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: caramel,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('LOGOUT'),
                  ),
                ],
              )
            : Column(
                children: [
                  const Icon(Icons.account_circle, size: 100, color: caramel),
                  const Text(
                    'ROLEX ACCOUNT',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: !isAdminLogin ? caramel : cream,
                            foregroundColor: !isAdminLogin
                                ? Colors.white
                                : dark,
                          ),
                          onPressed: () {
                            setState(() {
                              isAdminLogin = false;
                              isRegister = false;
                              nameController.clear();
                              emailController.clear();
                              passwordController.clear();
                            });
                          },
                          child: const Text('USER'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isAdminLogin ? caramel : cream,
                            foregroundColor: isAdminLogin ? Colors.white : dark,
                          ),
                          onPressed: () {
                            setState(() {
                              isAdminLogin = true;
                              isRegister = false;
                              nameController.clear();
                              emailController.clear();
                              passwordController.clear();
                            });
                          },
                          child: const Text('ADMIN'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  if (isRegister && !isAdminLogin)
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'First Name',
                        border: OutlineInputBorder(),
                      ),
                    ),

                  if (isRegister && !isAdminLogin) const SizedBox(height: 15),

                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: isAdminLogin
                          ? 'Admin Username'
                          : isRegister
                          ? 'Last Name'
                          : 'Full Name',
                      border: const OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: caramel,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: isRegister ? register : login,
                      child: Text(isRegister ? 'CREATE ACCOUNT' : 'LOGIN'),
                    ),
                  ),

                  if (!isAdminLogin)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          isRegister = !isRegister;
                          nameController.clear();
                          emailController.clear();
                          passwordController.clear();
                        });
                      },
                      child: Text(
                        isRegister
                            ? 'Already have an account? Login'
                            : 'Create a new account',
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'Pages/home_page.dart';
import 'Pages/collection_page.dart';
import 'Pages/special_offers_page.dart';
import 'Pages/account_page.dart';
import 'database/db_helper.dart';
import 'model/product.dart';

const Color beige = Color(0xFFF5EFE6);
const Color cream = Color(0xFFFFFBF5);
const Color sand = Color(0xFFE3D3BE);
const Color caramel = Color(0xFFB08D57);
const Color coffee = Color(0xFF6F4E37);
const Color dark = Color(0xFF3E2A1E);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await DBHelper.database;

  await DBHelper.insertProducts([
    Product(
      id: 1,
      name: 'Rolex Classic',
      description: 'Elegant classic luxury watch',
      price: 8500,
      image: 'so1.jpg',
      category: 'Classic',
    ),
    Product(
      id: 2,
      name: 'Rolex Gold',
      description: 'Luxury gold collection',
      price: 12000,
      image: 'so2.jpg',
      category: 'Gold',
    ),
    Product(
      id: 3,
      name: 'Rolex Silver',
      description: 'Elegant silver watch',
      price: 9500,
      image: 'so3.jpg',
      category: 'Silver',
    ),
    Product(
      id: 4,
      name: 'Rolex Luxury',
      description: 'Premium luxury watch',
      price: 15000,
      image: 'so4.jpg',
      category: 'Luxury',
    ),
    Product(
      id: 5,
      name: 'Rolex Sport',
      description: 'Modern sport collection',
      price: 10000,
      image: 'so5.jpg',
      category: 'Sport',
    ),
  ]);

  runApp(const RolexApp());
}

class RolexApp extends StatelessWidget {
  const RolexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rolex',
      theme: ThemeData(
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: caramel),
        appBarTheme: const AppBarTheme(
          backgroundColor: dark,
          foregroundColor: Colors.white,
        ),
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;

  final List<Widget> pages = const [
    HomePage(),
    CollectionPage(),
    SpecialOffersPage(),
    AccountPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: caramel,
        backgroundColor: dark,
        unselectedItemColor: coffee,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),

          BottomNavigationBarItem(icon: Icon(Icons.watch), label: 'Collection'),

          BottomNavigationBarItem(
            icon: Icon(Icons.local_offer),
            label: 'Special',
          ),

          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }
}

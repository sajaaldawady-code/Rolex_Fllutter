import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../database/db_helper.dart';
import '../model/product.dart';

const Color beige = Color(0xFFF5EFE6);
const Color cream = Color(0xFFFFFBF5);
const Color caramel = Color(0xFFB08D57);
const Color coffee = Color(0xFF6F4E37);
const Color dark = Color(0xFF3E2A1E);

class SpecialOffersPage extends StatefulWidget {
  const SpecialOffersPage({super.key});

  @override
  State<SpecialOffersPage> createState() => _SpecialOffersPageState();
}

class _SpecialOffersPageState extends State<SpecialOffersPage> {
  late VideoPlayerController controller;
  bool videoReady = false;

  final Set<int> favoriteIds = {};

  final List<Product> offerProducts = [
    Product(
      id: 3001,
      name: 'Rolex Classic Gold',
      description: 'Elegant gold Rolex watch with timeless design.',
      price: 10900,
      image: 'lib/assets/image/image/d5.jpg',
      category: 'offer',
    ),
    Product(
      id: 3002,
      name: 'Rolex Royal Silver',
      description: 'Luxury silver watch for a sophisticated style.',
      price: 12500,
      image: 'lib/assets/image/image/d6.jpg',
      category: 'offer',
    ),
    Product(
      id: 3003,
      name: 'Rolex Prestige',
      description: 'A premium Rolex watch with elegant details.',
      price: 14900,
      image: 'lib/assets/image/image/d7.jpg',
      category: 'offer',
    ),
    Product(
      id: 3004,
      name: 'Rolex Timeless',
      description: 'A timeless luxury watch with a unique design.',
      price: 9900,
      image: 'lib/assets/image/image/d2.jpg',
      category: 'offer',
    ),
  ];

  @override
  void initState() {
    super.initState();

    DBHelper.insertProducts(offerProducts);

    controller = VideoPlayerController.asset('lib/videos/v12.mp4');

    controller.initialize().then((_) {
      if (!mounted) return;

      setState(() {
        videoReady = true;
      });

      controller.setLooping(true);
      controller.setVolume(0);
      controller.play();
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> addFavorite(Product product) async {
    if (favoriteIds.contains(product.id)) return;

    await DBHelper.addFavorite(product);

    if (!mounted) return;

    setState(() {
      favoriteIds.add(product.id);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to favorites'),
        backgroundColor: coffee,
      ),
    );
  }

  Future<void> addCart(Product product) async {
    await DBHelper.addToCart(product);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart'),
        backgroundColor: caramel,
      ),
    );
  }

  Widget offerCard(Product product, String oldPrice) {
    return Container(
      width: 250,
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Image.asset(
              product.image,
              height: 210,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  oldPrice,
                  style: const TextStyle(
                    fontSize: 14,
                    color: coffee,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '\$${product.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: caramel,
                  ),
                ),

                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => addFavorite(product),
                      icon: Icon(
                        favoriteIds.contains(product.id)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: favoriteIds.contains(product.id)
                            ? Colors.red
                            : coffee,
                        size: 27,
                      ),
                      tooltip: 'Add to favorites',
                    ),

                    ElevatedButton.icon(
                      onPressed: () => addCart(product),
                      icon: const Icon(Icons.shopping_bag_outlined, size: 19),
                      label: const Text('Add to Cart'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: caramel,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget offerCardInfo(IconData icon, String title, String description) {
    return Container(
      width: 210,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 42, color: coffee),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Georgia',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, height: 1.5, color: coffee),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // VIDEO
              SizedBox(
                width: double.infinity,
                height: 250,
                child: videoReady
                    ? VideoPlayer(controller)
                    : const Center(
                        child: CircularProgressIndicator(color: caramel),
                      ),
              ),

              const SizedBox(height: 30),

              // EXCLUSIVE WATCHES
              const Text(
                'EXCLUSIVE WATCHES',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  letterSpacing: 3,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Special prices. Timeless luxury.',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                  color: coffee,
                ),
              ),

              const SizedBox(height: 30),

              // FOUR WATCHES WITH SPECIAL PRICES
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Wrap(
                  spacing: 20,
                  runSpacing: 25,
                  alignment: WrapAlignment.center,
                  children: [
                    offerCard(offerProducts[0], '\$12,500'),
                    offerCard(offerProducts[1], '\$14,000'),
                    offerCard(offerProducts[2], '\$16,500'),
                    offerCard(offerProducts[3], '\$11,500'),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // THREE OFFER CARDS
              const Text(
                'SPECIAL OFFERS',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 28,
                  letterSpacing: 4,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              const SizedBox(height: 12),

              const Text(
                'Exclusive Luxury. Timeless Elegance.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  color: coffee,
                ),
              ),

              const SizedBox(height: 35),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Wrap(
                  spacing: 18,
                  runSpacing: 20,
                  alignment: WrapAlignment.center,
                  children: [
                    offerCardInfo(
                      Icons.watch,
                      'Limited Editions',
                      'Discover exclusive Rolex editions crafted for those who value timeless luxury.',
                    ),

                    offerCardInfo(
                      Icons.favorite,
                      'Exclusive Offers',
                      'Explore special selections and exceptional luxury experiences.',
                    ),

                    offerCardInfo(
                      Icons.card_giftcard,
                      'Luxury Experience',
                      'A timeless design. An unforgettable gift. A piece of history.',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              const Text(
                'THE ART OF TIME',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  letterSpacing: 4,
                  fontSize: 18,
                  color: caramel,
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

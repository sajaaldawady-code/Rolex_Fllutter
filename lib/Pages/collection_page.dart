import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../database/db_helper.dart';
import '../model/product.dart';

const Color beige = Color(0xFFF5EFE6);
const Color cream = Color(0xFFFFFBF5);
const Color sand = Color(0xFFE3D3BE);
const Color caramel = Color(0xFFB08D57);
const Color coffee = Color(0xFF6F4E37);
const Color dark = Color(0xFF3E2A1E);

class CollectionPage extends StatefulWidget {
  const CollectionPage({super.key});

  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage> {
  List<Product> products = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    try {
      final List<Product> rolexWatches = [];

      // Men's watches
      final List<String> menImages = [
        'so1.jpg',
        'so2.jpg',
        'so3.jpg',
        'so4.jpg',
        'so5.jpg',
        'so6.jpg',
      ];

      for (int i = 0; i < menImages.length; i++) {
        rolexWatches.add(
          Product(
            id: 1001 + i,
            name: 'Rolex Men Watch ${i + 1}',
            description: 'Luxury Rolex watch for men',
            price: 8500 + (i * 500).toDouble(),
            image: 'lib/assets/image/image/${menImages[i]}',
            category: 'men',
          ),
        );
      }

      // Women's watches
      final List<String> womenImages = [
        'so7.jpg',
        'so8.jpg',
        'so9.jpg',
        'so10.jpg',
        'so12.jpg',
        'so13.jpg',
      ];

      for (int i = 0; i < womenImages.length; i++) {
        rolexWatches.add(
          Product(
            id: 2001 + i,
            name: 'Rolex Women Watch ${i + 1}',
            description: 'Luxury Rolex watch for women',
            price: 9000 + (i * 500).toDouble(),
            image: 'lib/assets/image/image/${womenImages[i]}',
            category: 'women',
          ),
        );
      }

      // Insert watches into SQLite
      await DBHelper.insertProducts(rolexWatches);

      // Load products from database
      products = await DBHelper.getProducts();
    } catch (e) {
      debugPrint('Products error: $e');
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  // Men's products
  List<Product> getMenProducts() {
    return products
        .where((p) => p.category.toLowerCase() == 'men')
        .take(6)
        .toList();
  }

  // Women's products
  List<Product> getWomenProducts() {
    return products
        .where((p) => p.category.toLowerCase() == 'women')
        .take(6)
        .toList();
  }

  // Add to favorites
  Future<void> addFavorite(Product product) async {
    try {
      await DBHelper.addFavorite(product);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${product.name} added to favorites'),
          backgroundColor: coffee,
        ),
      );
    } catch (e) {
      debugPrint('Favorite error: $e');
    }
  }

  // Add to shopping cart
  Future<void> addCart(Product product) async {
    try {
      await DBHelper.addToCart(product);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${product.name} added to cart'),
          backgroundColor: caramel,
        ),
      );
    } catch (e) {
      debugPrint('Cart error: $e');
    }
  }

  // Watch card
  Widget watchCard(Product product, String imagePath) {
    return Container(
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: caramel.withOpacity(0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: Image.asset(
                imagePath,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: sand,
                    width: double.infinity,
                    child: const Icon(Icons.watch, size: 60, color: coffee),
                  );
                },
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontWeight: FontWeight.bold,
                    color: dark,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: caramel,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    IconButton(
                      onPressed: () => addFavorite(product),
                      icon: const Icon(Icons.favorite_border, color: coffee),
                      tooltip: 'Add to favorites',
                    ),

                    IconButton(
                      onPressed: () => addCart(product),
                      icon: const Icon(
                        Icons.shopping_bag_outlined,
                        color: caramel,
                      ),
                      tooltip: 'Add to cart',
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

  // Men's and Women's watch sections
  Widget watchSection(String title, List<Product> list, List<String> images) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Georgia',
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
        ),

        const SizedBox(height: 10),

        Container(
          margin: const EdgeInsets.only(left: 20),
          width: 80,
          height: 3,
          color: caramel,
        ),

        const SizedBox(height: 20),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 15),
          itemCount: images.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 20,
            childAspectRatio: 0.58,
          ),

          itemBuilder: (context, index) {
            if (index < list.length) {
              return watchCard(list[index], images[index]);
            }

            final bool isMen = title.contains('Men');

            final Product product = Product(
              id: isMen ? 1001 + index : 2001 + index,
              name: isMen
                  ? 'Rolex Men Watch ${index + 1}'
                  : 'Rolex Women Watch ${index + 1}',
              description: 'Luxury Rolex Watch',
              price: isMen
                  ? 8500 + (index * 500).toDouble()
                  : 9000 + (index * 500).toDouble(),
              image: images[index],
              category: isMen ? 'men' : 'women',
            );

            return watchCard(product, images[index]);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      body: SafeArea(
        child: loading
            ? const Center(child: CircularProgressIndicator(color: caramel))
            : SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 30),

                    const Text(
                      'THE ROLEX COLLECTION',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 26,
                        letterSpacing: 3,
                        color: dark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Discover timeless luxury',
                      style: TextStyle(
                        color: coffee,
                        fontStyle: FontStyle.italic,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 35),

                    // LEFT PROMOTION
                    PromoSection(
                      image: 'lib/assets/image/image/d3.jpg',
                      video: 'lib/videos/v3.mp4',
                      text: 'Own a Piece of History.\nLimited Editions. Luxury Waits for No One.',
                      left: true,
                    ),

                    const SizedBox(height: 35),

                    // RIGHT PROMOTION
                    PromoSection(
                      image: 'lib/assets/image/image/d4.jpg',
                      video: 'lib/videos/v4.mp4',
                      text: 'One Design. Unmatched Prestige.\nReserve Your Favorite Edition Before It Sells Out.',
                      left: false,
                    ),

                    const SizedBox(height: 50),

                    // MEN'S WATCHES
                    watchSection("Men's Watches", getMenProducts(), [
                      'lib/assets/image/image/so1.jpg',
                      'lib/assets/image/image/so2.jpg',
                      'lib/assets/image/image/so3.jpg',
                      'lib/assets/image/image/so4.jpg',
                      'lib/assets/image/image/so5.jpg',
                      'lib/assets/image/image/so6.jpg',
                    ]),

                    const SizedBox(height: 45),

                    // WOMEN'S WATCHES
                    watchSection("Women's Watches", getWomenProducts(), [
                      'lib/assets/image/image/so7.jpg',
                      'lib/assets/image/image/so8.jpg',
                      'lib/assets/image/image/so9.jpg',
                      'lib/assets/image/image/so10.jpg',
                      'lib/assets/image/image/so11.jpg',
                      'lib/assets/image/image/so12.jpg',
                    ]),

                    const SizedBox(height: 40),

                    const Text(
                      'ROLEX  |  THE ART OF TIME',
                      style: TextStyle(
                        color: caramel,
                        letterSpacing: 3,
                        fontFamily: 'Georgia',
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

// PROMOTIONAL SECTION

class PromoSection extends StatelessWidget {
  final String image;
  final String video;
  final String text;
  final bool left;

  const PromoSection({
    super.key,
    required this.image,
    required this.video,
    required this.text,
    required this.left,
  });

  @override
  Widget build(BuildContext context) {
    final watchImage = GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => FullScreenVideo(video: video)),
        );
      },
      child: ClipPath(
        clipper: HalfCircleClipper(left: left),
        child: Image.asset(
          image,
          width: 165,
          height: 210,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 165,
              height: 210,
              color: sand,
              child: const Icon(Icons.watch, size: 55, color: coffee),
            );
          },
        ),
      ),
    );

    final textWidget = Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Georgia',
            fontSize: 17,
            height: 1.6,
            color: dark,
          ),
        ),
      ),
    );

    return Row(
      children: left ? [watchImage, textWidget] : [textWidget, watchImage],
    );
  }
}

// HALF CIRCLE IMAGE

class HalfCircleClipper extends CustomClipper<Path> {
  final bool left;

  HalfCircleClipper({required this.left});

  @override
  Path getClip(Size size) {
    final path = Path();

    if (left) {
      path.moveTo(0, 0);
      path.lineTo(size.width * 0.55, 0);
      path.arcToPoint(
        Offset(size.width * 0.55, size.height),
        radius: Radius.circular(size.height / 2),
        clockwise: true,
      );
      path.lineTo(0, size.height);
      path.close();
    } else {
      path.moveTo(size.width, 0);
      path.lineTo(size.width * 0.45, 0);
      path.arcToPoint(
        Offset(size.width * 0.45, size.height),
        radius: Radius.circular(size.height / 2),
        clockwise: false,
      );
      path.lineTo(size.width, size.height);
      path.close();
    }

    return path;
  }

  @override
  bool shouldReclip(covariant HalfCircleClipper oldClipper) {
    return oldClipper.left != left;
  }
}

// FULL SCREEN VIDEO

class FullScreenVideo extends StatefulWidget {
  final String video;

  const FullScreenVideo({super.key, required this.video});

  @override
  State<FullScreenVideo> createState() => _FullScreenVideoState();
}

class _FullScreenVideoState extends State<FullScreenVideo> {
  late VideoPlayerController controller;
  bool ready = false;

  @override
  void initState() {
    super.initState();

    controller = VideoPlayerController.asset(widget.video);

    controller
        .initialize()
        .then((_) {
          if (!mounted) return;

          setState(() {
            ready = true;
          });

          controller.setLooping(true);
          controller.play();
        })
        .catchError((error) {
          debugPrint('Video error: $error');
        });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: ready
            ? AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: VideoPlayer(controller),
              )
            : const CircularProgressIndicator(color: caramel),
      ),
      floatingActionButton: ready
          ? FloatingActionButton(
              backgroundColor: caramel,
              onPressed: () {
                if (controller.value.isPlaying) {
                  controller.pause();
                } else {
                  controller.play();
                }

                setState(() {});
              },
              child: Icon(
                controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
              ),
            )
          : null,
    );
  }
}

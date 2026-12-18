import 'package:flutter/material.dart';

import 'collection_page.dart';

const Color beige = Color(0xFFF5EFE6);
const Color cream = Color(0xFFFFFBF5);
const Color sand = Color(0xFFE3D3BE);
const Color caramel = Color(0xFFB08D57);
const Color coffee = Color(0xFF6F4E37);
const Color dark = Color(0xFF3E2A1E);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController scrollController = ScrollController();

  void goToCollection() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CollectionPage()),
    );
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  Widget buildHeroSection() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.88,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'lib/assets/image/image/w10.jpg',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: dark,
                child: const Center(
                  child: Icon(Icons.watch, color: caramel, size: 100),
                ),
              );
            },
          ),

          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomLeft,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.25),
                  Colors.black.withOpacity(0.80),
                ],
              ),
            ),
          ),

          Positioned(
            left: 25,
            bottom: 45,
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.85,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ROLEX',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 48,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 8,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'EXCELLENCE IS OUR STANDARD',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 21,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 1.5,
                      height: 1.4,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Elegance. Precision. Timelessness.',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 17,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 25),

                  ElevatedButton(
                    onPressed: () {
                      scrollController.animateTo(
                        scrollController.position.maxScrollExtent,
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeInOut,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: caramel,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 17,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    child: const Text(
                      'DISCOVER MORE',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        letterSpacing: 2,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCloudSection() {
    return Container(
      width: double.infinity,
      height: 720,
      color: beige,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // CLOUD TOP LEFT
          Positioned(
            top: 90,
            left: 30,
            child: Container(
              width: 190,
              height: 190,
              decoration: const BoxDecoration(
                color: cream,
                shape: BoxShape.circle,
              ),
            ),
          ),

          // CLOUD TOP RIGHT
          Positioned(
            top: 90,
            right: 30,
            child: Container(
              width: 190,
              height: 190,
              decoration: const BoxDecoration(
                color: cream,
                shape: BoxShape.circle,
              ),
            ),
          ),

          // CLOUD MIDDLE LEFT
          Positioned(
            top: 190,
            left: 15,
            child: Container(
              width: 190,
              height: 230,
              decoration: const BoxDecoration(
                color: cream,
                shape: BoxShape.circle,
              ),
            ),
          ),

          // CLOUD MIDDLE RIGHT
          Positioned(
            top: 190,
            right: 15,
            child: Container(
              width: 190,
              height: 230,
              decoration: const BoxDecoration(
                color: cream,
                shape: BoxShape.circle,
              ),
            ),
          ),

          // CLOUD MAIN BODY
          Positioned(
            top: 230,
            left: 10,
            right: 10,
            child: Container(
              height: 340,
              decoration: BoxDecoration(
                color: cream,
                borderRadius: BorderRadius.circular(180),
              ),
            ),
          ),

          // CLOUD CONTENT
          Positioned(
            top: 270,
            left: 30,
            right: 30,
            child: Column(
              children: [
                const Text(
                  'THE ROLEX EXPERIENCE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: dark,
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'One Design, Unmatched Prestige.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 21,
                    fontStyle: FontStyle.italic,
                    color: coffee,
                  ),
                ),

                const SizedBox(height: 15),

                const Text(
                  'Discover the art of luxury and the beauty of time.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 16,
                    height: 1.6,
                    color: coffee,
                  ),
                ),

                const SizedBox(height: 30),

                ElevatedButton(
                  onPressed: goToCollection,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: caramel,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 18,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  child: const Text(
                    'EXPLORE COLLECTION',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      letterSpacing: 2,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      body: SingleChildScrollView(
        controller: scrollController,
        child: Column(children: [buildHeroSection(), buildCloudSection()]),
      ),
    );
  }
}

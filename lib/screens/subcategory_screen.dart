import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'product_list_screen.dart';

class SubcategoryScreen extends StatelessWidget {
  final String category;

  const SubcategoryScreen({
    Key? key,
    required this.category,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<SubcategoryItem> subCategories = _getSubCategories(category);

    return Scaffold(
      backgroundColor: Colors.white,
      
      body: CustomScrollView(
        slivers: [
          // Stylish Header
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: Colors.black,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Category Banner Image
                  Image.network(
                    _getCategoryBanner(category),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF1A1A1A), Color(0xFF333333)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                  // Dark Overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.black.withOpacity(0.3),
                          Colors.black.withOpacity(0.7),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  // Content
                  SafeArea(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                category.toUpperCase(),
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${subCategories.length} Categories • ${_getTotalProducts(subCategories)} Products',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Section Title
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Text(
                'EXPLORE CATEGORIES',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ),

          // Category Grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  // Create pairs for 2-column layout
                  final firstIndex = index * 2;
                  final secondIndex = firstIndex + 1;
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SubcategoryCard(
                            item: subCategories[firstIndex],
                            category: category,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: secondIndex < subCategories.length
                              ? _SubcategoryCard(
                                  item: subCategories[secondIndex],
                                  category: category,
                                )
                              : const SizedBox(),
                        ),
                      ],
                    ),
                  );
                },
                childCount: (subCategories.length / 2).ceil(),
              ),
            ),
          ),

          // Bottom Padding
          const SliverToBoxAdapter(
            child: SizedBox(height: 40),
          ),
        ],
      ),
    );
  }

  String _getCategoryBanner(String category) {
    switch (category) {
      case 'Men':
        return 'https://images.unsplash.com/photo-1617137968427-85924c800a22';
      case 'Women':
        return 'https://images.unsplash.com/photo-1483985988355-763728e1935b';
      case 'Kids':
        return 'https://images.unsplash.com/photo-1503919545889-aef636e10ad4';
      case 'Shoes':
        return 'https://images.unsplash.com/photo-1542291026-7eec264c27ff';
      case 'Bags':
        return 'https://images.unsplash.com/photo-1584917865442-de89df76afd3';
      case 'Watches':
        return 'https://images.unsplash.com/photo-1524592094714-0f0654e20314';
      default:
        return 'https://images.unsplash.com/photo-1441986300917-64674bd600d8';
    }
  }

  int _getTotalProducts(List<SubcategoryItem> items) {
    return items.fold(0, (sum, item) => sum + item.productCount);
  }

  List<SubcategoryItem> _getSubCategories(String category) {
    switch (category) {
      case "Men":
        return [
          SubcategoryItem(
            name: "Shirts",
            image: "https://images.unsplash.com/photo-1596755094514-f87e34085b2c",
            productCount: 124,
          ),
          SubcategoryItem(
            name: "T-Shirts",
            image: "https://images.unsplash.com/photo-1521572163474-6864f9cf17ab",
            productCount: 236,
          ),
          SubcategoryItem(
            name: "Watches",
            image: "https://images.unsplash.com/photo-1524592094714-0f0654e20314",
            productCount: 89,
          ),
          SubcategoryItem(
            name: "Shoes",
            image: "https://images.unsplash.com/photo-1542291026-7eec264c27ff",
            productCount: 342,
          ),
          SubcategoryItem(
            name: "Bags",
            image: "https://images.unsplash.com/photo-1553062407-98eeb64c6a62",
            productCount: 45,
          ),
          SubcategoryItem(
            name: "Jeans",
            image: "https://images.unsplash.com/photo-1542272604-787c3835535d",
            productCount: 178,
          ),
          SubcategoryItem(
            name: "Jackets",
            image: "https://images.unsplash.com/photo-1551028719-00167b16eac5",
            productCount: 95,
          ),
        ];
      case "Women":
        return [
          SubcategoryItem(
            name: "Dress",
            image: "https://images.unsplash.com/photo-1572804013309-59a88b7e92f1",
            productCount: 445,
          ),
          SubcategoryItem(
            name: "Sandals",
            image: "https://images.unsplash.com/photo-1543163521-1bf539c55dd2",
            productCount: 232,
          ),
          SubcategoryItem(
            name: "Bags",
            image: "https://images.unsplash.com/photo-1584917865442-de89df76afd3",
            productCount: 178,
          ),
          SubcategoryItem(
            name: "Shoes",
            image: "https://images.unsplash.com/photo-1543163521-1bf539c55dd2",
            productCount: 156,
          ),
          SubcategoryItem(
            name: "Watches",
            image: "https://images.unsplash.com/photo-1524592094714-0f0654e20314",
            productCount: 67,
          ),
          SubcategoryItem(
            name: "Jewellery",
            image: "https://images.unsplash.com/photo-1535632066927-ab7c9ab60908",
            productCount: 356,
          ),
          SubcategoryItem(
            name: "Tops",
            image: "https://images.unsplash.com/photo-1564257631407-4deb1f99d992",
            productCount: 289,
          ),
        ];
      case "Kids":
        return [
          SubcategoryItem(
            name: "Tops",
            image: "https://images.unsplash.com/photo-1519238263530-99bdd11df2ea",
            productCount: 234,
          ),
          SubcategoryItem(
            name: "Shoes",
            image: "https://images.unsplash.com/photo-1555274175-75f79b09d5b8",
            productCount: 178,
          ),
          SubcategoryItem(
            name: "Toys",
            image: "https://images.unsplash.com/photo-1587654780291-39c9404d746b",
            productCount: 445,
          ),
          SubcategoryItem(
            name: "Dresses",
            image: "https://images.unsplash.com/photo-1518831959646-742c3a14ebf7",
            productCount: 122,
          ),
        ];
      case "Shoes":
        return [
          SubcategoryItem(
            name: "Men's Shoes",
            image: "https://images.unsplash.com/photo-1542291026-7eec264c27ff",
            productCount: 45,
          ),
          SubcategoryItem(
            name: "Women's Shoes",
            image: "https://images.unsplash.com/photo-1543163521-1bf539c55dd2",
            productCount: 38,
          ),
          SubcategoryItem(
            name: "Kids' Shoes",
            image: "https://images.unsplash.com/photo-1555274175-75f79b09d5b8",
            productCount: 25,
          ),
          SubcategoryItem(
            name: "Sports Shoes",
            image: "https://images.unsplash.com/photo-1606107557195-0e29a4b5b4aa",
            productCount: 67,
          ),
        ];
      case "Bags":
        return [
          SubcategoryItem(
            name: "Men's Bags",
            image: "https://images.unsplash.com/photo-1553062407-98eeb64c6a62",
            productCount: 32,
          ),
          SubcategoryItem(
            name: "Women's Bags",
            image: "https://images.unsplash.com/photo-1584917865442-de89df76afd3",
            productCount: 56,
          ),
          SubcategoryItem(
            name: "Backpacks",
            image: "https://images.unsplash.com/photo-1553062407-98eeb64c6a62",
            productCount: 28,
          ),
          SubcategoryItem(
            name: "Travel Bags",
            image: "https://images.unsplash.com/photo-1553062407-98eeb64c6a62",
            productCount: 19,
          ),
        ];
      case "Watches":
        return [
          SubcategoryItem(
            name: "Men's Watches",
            image: "https://images.unsplash.com/photo-1524592094714-0f0654e20314",
            productCount: 42,
          ),
          SubcategoryItem(
            name: "Women's Watches",
            image: "https://images.unsplash.com/photo-1522312346375-d1a52e2b99b3",
            productCount: 35,
          ),
          SubcategoryItem(
            name: "Smart Watches",
            image: "https://images.unsplash.com/photo-1546868871-7041f2a55e12",
            productCount: 18,
          ),
          SubcategoryItem(
            name: "Luxury Watches",
            image: "https://images.unsplash.com/photo-1523275335684-37898b6baf30",
            productCount: 24,
          ),
        ];
      default:
        return [];
    }
  }
}

/* ===================== SUBCATEGORY MODEL ===================== */
class SubcategoryItem {
  final String name;
  final String image;
  final int productCount;

  SubcategoryItem({
    required this.name,
    required this.image,
    required this.productCount,
  });
}

/* ===================== SUBCATEGORY CARD ===================== */
class _SubcategoryCard extends StatelessWidget {
  final SubcategoryItem item;
  final String category;

  const _SubcategoryCard({
    required this.item,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductListScreen(
              category: category,
              subCategory: item.name,
            ),
          ),
        );
      },
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image
              Image.network(
                item.image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.image, size: 40, color: Colors.grey),
                ),
              ),
              
              // Gradient Overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.1),
                      Colors.black.withOpacity(0.7),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              
              // Content
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name.toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${item.productCount} items',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.arrow_forward,
                            size: 14,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

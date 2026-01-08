import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  final String category;
  final String subCategory;

  const ProductListScreen({
    super.key,
    required this.category,
    required this.subCategory,
  });

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  String _sortBy = 'Recommended';
  bool _isGridView = true;

  final List<String> _sortOptions = [
    'Recommended',
    'Price: Low to High',
    'Price: High to Low',
    'Newest First',
    'Rating',
  ];

  @override
  Widget build(BuildContext context) {
    List<Product> products;
    
    // Handle special category types like "Men's Shoes", "Women's Watches", etc.
    if (widget.subCategory.contains("'s")) {
      // Parse subcategory like "Men's Shoes" -> category: Men, subCategory: Shoes
      final parts = widget.subCategory.split("'s ");
      if (parts.length == 2) {
        final targetCategory = parts[0]; // "Men", "Women", "Kids"
        final targetSubCategory = parts[1]; // "Shoes", "Bags", "Watches"
        products = Product.allProducts
            .where((p) => p.category == targetCategory && p.subCategory == targetSubCategory)
            .toList();
      } else {
        products = Product.allProducts
            .where((p) => p.subCategory == widget.subCategory)
            .toList();
      }
    } else if (widget.category == "Shoes" || widget.category == "Bags" || widget.category == "Watches") {
      // For categories like Shoes/Bags/Watches, filter by subCategory across all main categories
      if (widget.subCategory == "Sports Shoes") {
        products = Product.allProducts
            .where((p) => p.subCategory == "Shoes" && p.name.toLowerCase().contains("sport"))
            .toList();
      } else if (widget.subCategory == "Backpacks") {
        products = Product.allProducts
            .where((p) => p.subCategory == "Bags" && p.name.toLowerCase().contains("backpack"))
            .toList();
      } else if (widget.subCategory == "Travel Bags") {
        products = Product.allProducts
            .where((p) => p.subCategory == "Bags" && (p.name.toLowerCase().contains("travel") || p.name.toLowerCase().contains("duffle")))
            .toList();
      } else if (widget.subCategory == "Smart Watches") {
        products = Product.allProducts
            .where((p) => p.subCategory == "Watches" && (p.name.toLowerCase().contains("smart") || p.name.toLowerCase().contains("digital")))
            .toList();
      } else if (widget.subCategory == "Luxury Watches") {
        products = Product.allProducts
            .where((p) => p.subCategory == "Watches" && (p.name.toLowerCase().contains("gold") || p.name.toLowerCase().contains("diamond") || p.price > 5000))
            .toList();
      } else {
        // Default: show all products with matching subCategory
        products = Product.allProducts
            .where((p) => p.subCategory == widget.category)
            .toList();
      }
    } else {
      // Standard filtering by category and subCategory
      products = Product.allProducts
          .where((p) => p.category == widget.category && p.subCategory == widget.subCategory)
          .toList();
    }

    // Apply sorting
    if (_sortBy == 'Price: Low to High') {
      products.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sortBy == 'Price: High to Low') {
      products.sort((a, b) => b.price.compareTo(a.price));
    } else if (_sortBy == 'Rating') {
      products.sort((a, b) => b.rating.compareTo(a.rating));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Column(
          children: [
            Text(
              widget.subCategory.toUpperCase(),
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
                color: Colors.black,
              ),
            ),
            Text(
              '${products.length} items',
              style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.grey.shade200),
        ),
      ),

      body: Column(
        children: [
          // Filter & Sort Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                // Sort Button
                Expanded(
                  child: GestureDetector(
                    onTap: _showSortSheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.sort, size: 18),
                          const SizedBox(width: 6),
                          Text('SORT', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Filter Button
                Expanded(
                  child: GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.filter_list, size: 18),
                          const SizedBox(width: 6),
                          Text('FILTER', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // View Toggle
                GestureDetector(
                  onTap: () => setState(() => _isGridView = !_isGridView),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      _isGridView ? Icons.grid_view : Icons.view_list,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Products
          Expanded(
            child: products.isEmpty
                ? _buildEmptyState()
                : _isGridView
                    ? GridView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: products.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.58,
                        ),
                        itemBuilder: (_, i) => ProductCard(product: products[i]),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: products.length,
                        itemBuilder: (_, i) => _ProductListItem(product: products[i]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.inventory_2_outlined, size: 56, color: Colors.grey.shade400),
            ),
            const SizedBox(height: 24),
            Text(
              'No products yet',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'We\'re adding more products soon.\nCheck back later!',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'SORT BY',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 12),
            ..._sortOptions.map((option) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(option, style: GoogleFonts.poppins(fontSize: 14)),
              trailing: _sortBy == option
                  ? const Icon(Icons.check, color: Colors.black)
                  : null,
              onTap: () {
                setState(() => _sortBy = option);
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }
}

/* ===================== LIST VIEW ITEM ===================== */
class _ProductListItem extends StatelessWidget {
  final Product product;

  const _ProductListItem({required this.product});

  @override
  Widget build(BuildContext context) {
    final originalPrice = (product.price * 1.3).toInt();
    final wishlist = context.watch<WishlistProvider>();
    final isFavorite = wishlist.isFavorite(product.id);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                product.imageUrl,
                width: 100,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 100,
                  height: 120,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.image, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 14),
            
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.brand ?? 'SHOPLY',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '₹${product.price}',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '₹$originalPrice',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '30% OFF',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(
                        '${product.rating}',
                        style: GoogleFonts.poppins(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Actions
            Column(
              children: [
                GestureDetector(
                  onTap: () => wishlist.toggleFavorite(product),
                  child: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : Colors.grey,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    context.read<CartProvider>().addToCart(product);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Added to bag!', style: GoogleFonts.poppins(fontSize: 13)),
                        backgroundColor: Colors.black,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

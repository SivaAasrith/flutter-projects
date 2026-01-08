/* ===================== REVIEW MODEL ===================== */
class Review {
  final String id;
  final String userName;
  final String comment;
  final int rating; // 1-5
  final DateTime date;
  final String? userAvatar;

  Review({
    required this.id,
    required this.userName,
    required this.comment,
    required this.rating,
    required this.date,
    this.userAvatar,
  });

  /* ===================== MOCK REVIEWS ===================== */
  static List<Review> getMockReviews(String productId) {
    // Generate consistent reviews based on product ID
    final reviews = <Review>[
      Review(
        id: '${productId}_r1',
        userName: 'Rahul S.',
        comment: 'Excellent product! The quality exceeded my expectations. Highly recommend to everyone.',
        rating: 5,
        date: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Review(
        id: '${productId}_r2',
        userName: 'Priya M.',
        comment: 'Good value for money. Delivery was quick and packaging was neat.',
        rating: 4,
        date: DateTime.now().subtract(const Duration(days: 5)),
      ),
      Review(
        id: '${productId}_r3',
        userName: 'Amit K.',
        comment: 'Nice product, exactly as shown in the pictures. Very satisfied with my purchase!',
        rating: 5,
        date: DateTime.now().subtract(const Duration(days: 8)),
      ),
      Review(
        id: '${productId}_r4',
        userName: 'Sneha R.',
        comment: 'Decent quality. Could be better for the price but overall good.',
        rating: 3,
        date: DateTime.now().subtract(const Duration(days: 12)),
      ),
      Review(
        id: '${productId}_r5',
        userName: 'Vikram P.',
        comment: 'Love it! Will definitely buy again. Great customer service too.',
        rating: 5,
        date: DateTime.now().subtract(const Duration(days: 15)),
      ),
    ];

    // Return 3-5 reviews based on product ID hash
    final count = 3 + (productId.hashCode.abs() % 3);
    return reviews.take(count).toList();
  }

  /* ===================== CALCULATE AVERAGE RATING ===================== */
  static double getAverageRating(List<Review> reviews) {
    if (reviews.isEmpty) return 0;
    final total = reviews.fold<int>(0, (sum, r) => sum + r.rating);
    return total / reviews.length;
  }
}

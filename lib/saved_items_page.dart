import 'package:flutter/material.dart';
import 'models.dart';
import 'theme.dart';

class SavedItemsPage extends StatelessWidget {
  final List<Product> savedProducts;
  final Function(Product) onRemoveSaved;
  final Function(Product) onAddToCart;

  const SavedItemsPage({
    super.key,
    required this.savedProducts,
    required this.onRemoveSaved,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SAVED ITEMS"),
      ),
      body: savedProducts.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: AppTheme.goldenCardDecoration(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.favorite_border, size: 64, color: AppTheme.primaryGold),
                      const SizedBox(height: 16),
                      Text(
                        "Your Wishlist is Empty",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Save products you like to view them later here.",
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: savedProducts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final p = savedProducts[index];
                return Container(
                  decoration: AppTheme.goldenCardDecoration(),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      // Product image
                      Image.network(
                        p.imageUrl,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 80,
                          height: 80,
                          color: AppTheme.grey,
                          child: const Icon(Icons.image),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              p.category,
                              style: TextStyle(color: Colors.grey[600], fontSize: 12),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "₹${p.price.toStringAsFixed(2)}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                color: AppTheme.darkGold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Actions
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.favorite, color: Colors.red),
                            onPressed: () => onRemoveSaved(p),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_shopping_cart, color: AppTheme.black),
                            onPressed: () {
                              onAddToCart(p);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Added to Cart!'),
                                  duration: Duration(seconds: 1),
                                  backgroundColor: AppTheme.primaryGold,
                                ),
                              );
                            },
                          ),
                        ],
                      )
                    ],
                  ),
                );
              },
            ),
    );
  }
}

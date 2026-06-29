import 'package:flutter/material.dart';
import 'api_service.dart';
import 'models.dart';
import 'theme.dart';
import 'cart_drawer.dart';
import 'saved_items_page.dart';
import 'admin_login_dialog.dart';
import 'admin_page.dart';

class HomePage extends StatefulWidget {
  final UserModel currentUser;
  final VoidCallback onSignOut;

  const HomePage({
    super.key,
    required this.currentUser,
    required this.onSignOut,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  // E-commerce state
  List<Product> _products = [];
  List<CartItem> _cartItems = [];
  List<Product> _savedProducts = [];
  bool _isLoading = false;
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final list = await ApiService.fetchProducts(category: _selectedCategory);
      setState(() {
        _products = list;
      });
    } catch (e) {
      debugPrint("Error fetching products: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Cart operations
  void _addToCart(Product product, {bool openDrawer = false}) {
    setState(() {
      final index = _cartItems.indexWhere((item) => item.product.id == product.id);
      if (index >= 0) {
        _cartItems[index].quantity += 1;
      } else {
        _cartItems.add(CartItem(product: product, quantity: 1));
      }
    });

    if (openDrawer) {
      _scaffoldKey.currentState?.openEndDrawer();
    }
  }

  void _removeFromCart(Product product) {
    setState(() {
      _cartItems.removeWhere((item) => item.product.id == product.id);
    });
  }

  void _updateCartQuantity(Product product, int newQty) {
    setState(() {
      final index = _cartItems.indexWhere((item) => item.product.id == product.id);
      if (index >= 0) {
        _cartItems[index].quantity = newQty;
      }
    });
  }

  void _clearCart() {
    setState(() {
      _cartItems.clear();
    });
  }

  // Save / Wishlist operations
  void _toggleSaveProduct(Product product) {
    setState(() {
      final isSaved = _savedProducts.any((p) => p.id == product.id);
      if (isSaved) {
        _savedProducts.removeWhere((p) => p.id == product.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Removed from Saved Items'), duration: Duration(seconds: 1)),
        );
      } else {
        _savedProducts.add(product);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved to Wishlist!', style: TextStyle(color: AppTheme.black)), duration: Duration(seconds: 1), backgroundColor: AppTheme.primaryGold),
        );
      }
    });
  }

  // Open secure admin panel
  void _openAdminPanel() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AdminLoginDialog(
        onVerificationSuccess: () {
          // Open Admin Page with verifying key
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AdminPage(verifiedPin: '1234'),
            ),
          ).then((_) {
            // Reload products in case admin changed the list
            _loadProducts();
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        toolbarHeight: 70,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.primaryGold,
                border: AppTheme.getBorder(width: 1.0),
              ),
              child: const Icon(Icons.language, size: 20, color: AppTheme.black),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "SANJERI",
                  style: textTheme.headlineMedium?.copyWith(
                    fontSize: 18,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Text(
                  "GLOBAL TRADE",
                  style: TextStyle(
                    fontSize: 8,
                    color: AppTheme.darkGold,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Navigation Actions for Web/Desktop
          if (isDesktop) ...[
            TextButton.icon(
              icon: const Icon(Icons.storefront_outlined, color: AppTheme.black),
              label: const Text("Storefront", style: TextStyle(color: AppTheme.black, fontWeight: FontWeight.bold)),
              onPressed: () {},
            ),
            TextButton.icon(
              icon: const Icon(Icons.favorite_outline, color: AppTheme.black),
              label: const Text("Wishlist", style: TextStyle(color: AppTheme.black, fontWeight: FontWeight.bold)),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (ctx) => SavedItemsPage(
                    savedProducts: _savedProducts,
                    onRemoveSaved: _toggleSaveProduct,
                    onAddToCart: (p) => _addToCart(p),
                  ),
                ),
              ),
            ),
            TextButton.icon(
              icon: const Icon(Icons.admin_panel_settings_outlined, color: AppTheme.black),
              label: const Text("Admin Dashboard", style: TextStyle(color: AppTheme.black, fontWeight: FontWeight.bold)),
              onPressed: _openAdminPanel,
            ),
            const SizedBox(width: 16),
          ],

          // Shopping Cart Button
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_bag_outlined, color: AppTheme.black, size: 28),
                onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
              ),
              if (_cartItems.isNotEmpty)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGold,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.black, width: 1.0),
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      _cartItems.fold<int>(0, (sum, item) => sum + item.quantity).toString(),
                      style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: AppTheme.black),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          
          // User profile menu
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle_outlined, color: AppTheme.black, size: 28),
            onSelected: (value) {
              if (value == 'logout') {
                widget.onSignOut();
              } else if (value == 'admin' && !isDesktop) {
                _openAdminPanel();
              } else if (value == 'saved' && !isDesktop) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (ctx) => SavedItemsPage(
                      savedProducts: _savedProducts,
                      onRemoveSaved: _toggleSaveProduct,
                      onAddToCart: (p) => _addToCart(p),
                    ),
                  ),
                );
              }
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem(
                enabled: false,
                child: Text(
                  "Signed in as\n${widget.currentUser.name}",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.darkGold),
                ),
              ),
              const PopupMenuDivider(),
              if (!isDesktop) ...[
                const PopupMenuItem(
                  value: 'saved',
                  child: Row(
                    children: [
                      Icon(Icons.favorite_outline, size: 20),
                      SizedBox(width: 8),
                      Text("Saved Wishlist"),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'admin',
                  child: Row(
                    children: [
                      Icon(Icons.admin_panel_settings_outlined, size: 20),
                      SizedBox(width: 8),
                      Text("Admin Panel"),
                    ],
                  ),
                ),
              ],
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.exit_to_app, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text("Sign Out", style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      endDrawer: CartDrawer(
        cartItems: _cartItems,
        currentUser: widget.currentUser,
        onRemoveItem: _removeFromCart,
        onUpdateQuantity: _updateCartQuantity,
        onClearCart: _clearCart,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _loadProducts();
        },
        color: AppTheme.primaryGold,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero Banner with white background, golden typography, and black lines
              Container(
                decoration: const BoxDecoration(
                  color: AppTheme.white,
                  border: Border(bottom: BorderSide(color: AppTheme.black, width: 2.0)),
                ),
                padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.lightGold,
                        border: AppTheme.getBorder(width: 1.0),
                      ),
                      child: const Text(
                        "EXCLUSIVE MENS WEAR COLLECTION",
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppTheme.darkGold, letterSpacing: 2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Elevate Your Wardrobe",
                      style: textTheme.headlineMedium?.copyWith(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Explore premium quality Shirts, Jeans, and T-Shirts designed with golden standards.",
                      style: TextStyle(fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton(
                      onPressed: () {
                        // Scroll down to catalog
                      },
                      child: const Text("SHOP NOW"),
                    )
                  ],
                ),
              ),

              // Filter Tabs
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Jeans', 'Shirt', 'T-shirt'].map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 12.0),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _selectedCategory = cat;
                            });
                            _loadProducts();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected ? AppTheme.primaryGold : AppTheme.white,
                              border: AppTheme.getBorder(),
                            ),
                            child: Text(
                              cat.toUpperCase(),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              // Product Grid
              _isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(64.0),
                        child: CircularProgressIndicator(color: AppTheme.primaryGold),
                      ),
                    )
                  : _products.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(48.0),
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(border: AppTheme.getBorder()),
                              child: const Text("No products available in this category.", style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _products.length,
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: MediaQuery.of(context).size.width > 900
                                  ? 3
                                  : MediaQuery.of(context).size.width > 600
                                      ? 2
                                      : 1,
                              crossAxisSpacing: 20,
                              mainAxisSpacing: 20,
                              childAspectRatio: 0.72,
                            ),
                            itemBuilder: (ctx, idx) {
                              final p = _products[idx];
                              final isSaved = _savedProducts.any((sp) => sp.id == p.id);
                              
                              return Container(
                                decoration: AppTheme.goldenCardDecoration(color: AppTheme.white),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // Image with Save (heart) overlay
                                    Expanded(
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          Image.network(
                                            p.imageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => Container(
                                              color: AppTheme.grey,
                                              child: const Icon(Icons.image, size: 48),
                                            ),
                                          ),
                                          Positioned(
                                            top: 8,
                                            right: 8,
                                            child: InkWell(
                                              onTap: () => _toggleSaveProduct(p),
                                              child: Container(
                                                padding: const EdgeInsets.all(6),
                                                decoration: const BoxDecoration(
                                                  color: AppTheme.white,
                                                  shape: BoxShape.circle,
                                                  boxShadow: [BoxShadow(color: AppTheme.black, offset: Offset(2, 2))],
                                                ),
                                                child: Icon(
                                                  isSaved ? Icons.favorite : Icons.favorite_border,
                                                  color: isSaved ? Colors.red : AppTheme.black,
                                                  size: 18,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: 8,
                                            top: 8,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: AppTheme.primaryGold,
                                                border: AppTheme.getBorder(width: 1.0),
                                              ),
                                              child: Text(
                                                p.category.toUpperCase(),
                                                style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                    const Divider(color: AppTheme.black, height: 1.5, thickness: 1.5),

                                    // Content details
                                    Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            p.name,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            p.description,
                                            style: TextStyle(color: Colors.grey[700], fontSize: 12),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            "₹${p.price.toStringAsFixed(2)}",
                                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppTheme.darkGold),
                                          ),
                                          const SizedBox(height: 12),
                                          
                                          // Action Buttons
                                          Row(
                                            children: [
                                              Expanded(
                                                child: ElevatedButton(
                                                  onPressed: () => _addToCart(p),
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: AppTheme.white,
                                                    foregroundColor: AppTheme.black,
                                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                                  ),
                                                  child: const Text("ADD TO CART", style: TextStyle(fontSize: 11)),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: ElevatedButton(
                                                  onPressed: () {
                                                    _addToCart(p);
                                                    _scaffoldKey.currentState?.openEndDrawer();
                                                  },
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: AppTheme.primaryGold,
                                                    foregroundColor: AppTheme.black,
                                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                                  ),
                                                  child: const Text("BUY NOW", style: TextStyle(fontSize: 11)),
                                                ),
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
              const SizedBox(height: 48),

              // Contact & Support Information Section
              Container(
                decoration: const BoxDecoration(
                  color: AppTheme.lightGold,
                  border: Border(top: BorderSide(color: AppTheme.black, width: 2.0)),
                ),
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  children: [
                    const Text(
                      "SANJERI GLOBAL TRADE",
                      style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 18),
                    ),
                    const SizedBox(height: 6),
                    const Text("Premium E-Commerce Trading Base", style: TextStyle(color: AppTheme.darkGold, fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 24),
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          constraints: const BoxConstraints(maxWidth: 600),
                          child: Wrap(
                            spacing: 24,
                            runSpacing: 24,
                            alignment: WrapAlignment.center,
                            children: [
                              _buildContactCard(
                                icon: Icons.phone_android,
                                title: "Phone Support",
                                value: "+91 8530000842",
                              ),
                              _buildContactCard(
                                icon: Icons.mail_outline,
                                title: "Email Support",
                                value: "mujamilmistari786@gmail.com",
                              ),
                              _buildContactCard(
                                icon: Icons.location_on_outlined,
                                title: "Headquarters",
                                value: "Mumbai, Maharashtra, India",
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      "© 2026 Sanjeri Global Trade. All Rights Reserved. Bordered in Black, Crafted in Gold.",
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                      textAlign: TextAlign.center,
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

  Widget _buildContactCard({required IconData icon, required String title, required String value}) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        border: AppTheme.getBorder(),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.primaryGold, size: 28),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 12), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

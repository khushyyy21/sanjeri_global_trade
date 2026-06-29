import 'package:flutter/material.dart';
import 'api_service.dart';
import 'models.dart';
import 'theme.dart';

class CartDrawer extends StatefulWidget {
  final List<CartItem> cartItems;
  final UserModel currentUser;
  final Function(Product) onRemoveItem;
  final Function(Product, int) onUpdateQuantity;
  final VoidCallback onClearCart;

  const CartDrawer({
    super.key,
    required this.cartItems,
    required this.currentUser,
    required this.onRemoveItem,
    required this.onUpdateQuantity,
    required this.onClearCart,
  });

  @override
  State<CartDrawer> createState() => _CartDrawerState();
}

class _CartDrawerState extends State<CartDrawer> {
  bool _isCheckingOut = false;
  bool _isOrderSuccess = false;
  int _lastOrderId = 0;
  bool _isPlacingOrder = false;

  // Checkout Form Keys & Controllers
  final _checkoutFormKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  double get subtotal => widget.cartItems.fold(0, (sum, item) => sum + item.totalPrice);

  @override
  void initState() {
    super.initState();
    // Pre-populate fields from current logged in user
    _nameController.text = widget.currentUser.name;
    _phoneController.text = widget.currentUser.phone;
    _emailController.text = widget.currentUser.email;
  }

  Future<void> _placeOrder() async {
    if (!_checkoutFormKey.currentState!.validate()) return;

    setState(() {
      _isPlacingOrder = true;
    });

    final String address = _addressController.text.trim();
    final String phone = _phoneController.text.trim();
    final String email = _emailController.text.trim();

    try {
      final res = await ApiService.createOrder(
        userId: widget.currentUser.uid,
        totalAmount: subtotal,
        shippingAddress: address,
        contactPhone: phone,
        contactEmail: email,
        cartItems: widget.cartItems,
      );

      if (res['status'] == 'success') {
        setState(() {
          _lastOrderId = res['order_id'];
          _isOrderSuccess = true;
          _isCheckingOut = false;
        });
        widget.onClearCart();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Checkout failed. Please try again.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Network error. Unable to place order.')),
      );
    } finally {
      setState(() {
        _isPlacingOrder = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Drawer(
      width: MediaQuery.of(context).size.width > 480 ? 440 : MediaQuery.of(context).size.width * 0.85,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: AppTheme.black, width: 2.0),
        borderRadius: BorderRadius.zero,
      ),
      backgroundColor: AppTheme.white,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: _isOrderSuccess
              ? _buildSuccessScreen(textTheme)
              : _isCheckingOut
                  ? _buildCheckoutScreen(textTheme)
                  : _buildCartScreen(textTheme),
        ),
      ),
    );
  }

  // View A: The standard shopping cart item list
  Widget _buildCartScreen(TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("YOUR SHOPPING CART", style: textTheme.titleLarge?.copyWith(fontSize: 18)),
            IconButton(
              icon: const Icon(Icons.close, color: AppTheme.black),
              onPressed: () => Navigator.of(context).pop(),
            )
          ],
        ),
        const Divider(color: AppTheme.black, thickness: 1.5),
        const SizedBox(height: 12),

        Expanded(
          child: widget.cartItems.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.shopping_bag_outlined, size: 64, color: AppTheme.primaryGold),
                      const SizedBox(height: 16),
                      Text("Your cart is empty", style: textTheme.titleLarge?.copyWith(fontSize: 16)),
                      const SizedBox(height: 8),
                      const Text("Browse products and add items to your cart."),
                    ],
                  ),
                )
              : ListView.separated(
                  itemCount: widget.cartItems.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (ctx, idx) {
                    final item = widget.cartItems[idx];
                    return Container(
                      decoration: BoxDecoration(
                        border: AppTheme.getBorder(),
                        color: AppTheme.white,
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          Image.network(
                            item.product.imageUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 60,
                              height: 60,
                              color: AppTheme.grey,
                              child: const Icon(Icons.image),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.product.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  "₹${item.product.price} • ${item.product.category}",
                                  style: TextStyle(color: Colors.grey[700], fontSize: 12),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        if (item.quantity > 1) {
                                          widget.onUpdateQuantity(item.product, item.quantity - 1);
                                        } else {
                                          widget.onRemoveItem(item.product);
                                        }
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: BoxDecoration(border: AppTheme.getBorder(width: 1)),
                                        child: const Icon(Icons.remove, size: 14),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                      child: Text(
                                        item.quantity.toString(),
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        widget.onUpdateQuantity(item.product, item.quantity + 1);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: BoxDecoration(border: AppTheme.getBorder(width: 1)),
                                        child: const Icon(Icons.add, size: 14),
                                      ),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () => widget.onRemoveItem(item.product),
                          )
                        ],
                      ),
                    );
                  },
                ),
        ),
        const SizedBox(height: 12),
        const Divider(color: AppTheme.black, thickness: 1.5),
        const SizedBox(height: 12),

        // Cart Drawer Footer
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Subtotal", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(
                  "₹${subtotal.toStringAsFixed(2)}",
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppTheme.darkGold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              color: AppTheme.lightGold,
              child: const Row(
                children: [
                  Icon(Icons.local_shipping, size: 18, color: AppTheme.darkGold),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Cash on Delivery (COD) Only",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.darkGold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: widget.cartItems.isEmpty
                  ? null
                  : () {
                      setState(() {
                        _isCheckingOut = true;
                      });
                    },
              child: const Text("PROCEED TO CHECKOUT"),
            )
          ],
        )
      ],
    );
  }

  // View B: The shipping details inputs
  Widget _buildCheckoutScreen(TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: AppTheme.black),
              onPressed: () {
                setState(() {
                  _isCheckingOut = false;
                });
              },
            ),
            const SizedBox(width: 8),
            Text("CHECKOUT (COD)", style: textTheme.titleLarge?.copyWith(fontSize: 18)),
          ],
        ),
        const Divider(color: AppTheme.black, thickness: 1.5),
        const SizedBox(height: 12),

        Expanded(
          child: SingleChildScrollView(
            child: Form(
              key: _checkoutFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Order Summary box
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.lightGold,
                      border: AppTheme.getBorder(),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("ORDER SUMMARY", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.darkGold)),
                        const SizedBox(height: 8),
                        ...widget.cartItems.map((item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text("${item.product.name} x ${item.quantity}", style: const TextStyle(fontSize: 13))),
                              Text("₹${item.totalPrice.toStringAsFixed(2)}", style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                        )).toList(),
                        const Divider(color: AppTheme.black),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Total Payable (COD):", style: TextStyle(fontWeight: FontWeight.bold)),
                            Text("₹${subtotal.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkGold)),
                          ],
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Delivery Form
                  const Text("SHIPPING DETAILS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: "Full Name"),
                    validator: (val) => val == null || val.trim().isEmpty ? "Please enter recipient name" : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: "Mobile Number"),
                    validator: (val) => val == null || !RegExp(r'^[0-9]{10}$').hasMatch(val.trim())
                        ? "Please enter 10 digits mobile number"
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: "Email Address"),
                    validator: (val) => val == null || !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(val.trim())
                        ? "Please enter valid email"
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _addressController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: "Full Shipping Address",
                      hintText: "Street Name, City, State, Pincode",
                    ),
                    validator: (val) => val == null || val.trim().isEmpty ? "Please enter shipping address" : null,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),

        const Divider(color: AppTheme.black, thickness: 1.5),
        const SizedBox(height: 12),
        _isPlacingOrder
            ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold))
            : ElevatedButton(
                onPressed: _placeOrder,
                child: const Text("PLACE COD ORDER"),
              ),
      ],
    );
  }

  // View C: Order success screen
  Widget _buildSuccessScreen(TextTheme textTheme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.check_circle_outline, size: 80, color: Colors.green),
        const SizedBox(height: 16),
        Text(
          "ORDER SUCCESSFUL!",
          style: textTheme.headlineMedium?.copyWith(color: Colors.green, fontSize: 22, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        const Text(
          "Your Cash on Delivery order has been successfully placed.",
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Container(
          decoration: AppTheme.goldenCardDecoration(color: AppTheme.lightGold),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                "Order ID: #SGT-$_lastOrderId",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              const Text("Estimated delivery: 3-5 Business Days", style: TextStyle(fontSize: 13)),
              const SizedBox(height: 4),
              const Text("Support Contact: 8530000842", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: () {
            setState(() {
              _isOrderSuccess = false;
              _isCheckingOut = false;
            });
            Navigator.of(context).pop(); // Close drawer
          },
          child: const Text("CONTINUE SHOPPING"),
        )
      ],
    );
  }
}

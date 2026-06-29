import 'package:flutter/material.dart';
import 'api_service.dart';
import 'models.dart';
import 'theme.dart';

class AdminPage extends StatefulWidget {
  final String verifiedPin;

  const AdminPage({super.key, required this.verifiedPin});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Manage Products State
  List<Product> _products = [];
  bool _productsLoading = false;
  
  // Manage Orders State
  List<OrderModel> _orders = [];
  bool _ordersLoading = false;

  // Add Product Form State
  final _productFormKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _imgUrlController = TextEditingController();
  String _selectedCategory = 'Jeans'; // Default
  bool _isAddingProduct = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadProducts();
    _loadOrders();
  }

  Future<void> _loadProducts() async {
    setState(() => _productsLoading = true);
    try {
      final list = await ApiService.fetchProducts();
      setState(() => _products = list);
    } catch (e) {
      debugPrint("Error loading products: $e");
    } finally {
      setState(() => _productsLoading = false);
    }
  }

  Future<void> _loadOrders() async {
    setState(() => _ordersLoading = true);
    try {
      final list = await ApiService.fetchAllOrders(widget.verifiedPin);
      setState(() => _orders = list);
    } catch (e) {
      debugPrint("Error loading orders: $e");
    } finally {
      setState(() => _ordersLoading = false);
    }
  }

  Future<void> _addNewProduct() async {
    if (!_productFormKey.currentState!.validate()) return;

    setState(() => _isAddingProduct = true);
    final String name = _nameController.text.trim();
    final String desc = _descController.text.trim();
    final double price = double.parse(_priceController.text.trim());
    final String img = _imgUrlController.text.trim();

    try {
      final res = await ApiService.addProduct(name, desc, price, img, _selectedCategory, widget.verifiedPin);
      if (res['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product added successfully!', style: TextStyle(color: AppTheme.black)), backgroundColor: AppTheme.primaryGold),
        );
        // Reset form
        _nameController.clear();
        _descController.clear();
        _priceController.clear();
        _imgUrlController.clear();
        _loadProducts();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Failed to add product.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Network error adding product.')),
      );
    } finally {
      setState(() => _isAddingProduct = false);
    }
  }

  Future<void> _deleteProduct(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(side: BorderSide(color: AppTheme.black, width: 1.5), borderRadius: BorderRadius.zero),
        title: const Text("Delete Product"),
        content: const Text("Are you sure you want to delete this product from the catalog?"),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text("CANCEL", style: TextStyle(color: AppTheme.black))),
          ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text("DELETE")),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final res = await ApiService.deleteProduct(id, widget.verifiedPin);
      if (res['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product deleted successfully!'), backgroundColor: AppTheme.primaryGold),
        );
        _loadProducts();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Failed to delete.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Network error deleting product.')),
      );
    }
  }

  Future<void> _updateStatus(int orderId, String newStatus) async {
    try {
      final res = await ApiService.updateOrderStatus(orderId, newStatus, widget.verifiedPin);
      if (res['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order Status updated to $newStatus.'), backgroundColor: AppTheme.primaryGold),
        );
        _loadOrders();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Update failed.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Network error updating status.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ADMIN DASHBOARD"),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryGold,
          labelColor: AppTheme.black,
          unselectedLabelColor: Colors.grey[600],
          tabs: const [
            Tab(icon: Icon(Icons.inventory_2_outlined), text: "Manage Catalog"),
            Tab(icon: Icon(Icons.local_shipping_outlined), text: "Track Orders"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCatalogTab(),
          _buildOrdersTab(),
        ],
      ),
    );
  }

  Widget _buildCatalogTab() {
    return RefreshIndicator(
      onRefresh: () async {
        await _loadProducts();
      },
      color: AppTheme.primaryGold,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Add Product Form Section
            Container(
              decoration: AppTheme.goldenCardDecoration(color: AppTheme.white),
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _productFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "ADD NEW PRODUCT",
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1),
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: AppTheme.black, thickness: 1.5),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(labelText: "Product Category"),
                      items: ['Jeans', 'Shirt', 'T-shirt']
                          .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedCategory = val);
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: "Product Name"),
                      validator: (val) => val == null || val.trim().isEmpty ? "Please enter product name" : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: "Price (₹)", hintText: "e.g., 999.00"),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return "Please enter price";
                        if (double.tryParse(val.trim()) == null || double.parse(val.trim()) <= 0) {
                          return "Enter a valid positive number";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _imgUrlController,
                      decoration: const InputDecoration(labelText: "Image URL", hintText: "https://..."),
                      validator: (val) => val == null || val.trim().isEmpty ? "Please enter image URL" : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descController,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: "Description (optional)"),
                    ),
                    const SizedBox(height: 20),
                    _isAddingProduct
                        ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold))
                        : ElevatedButton(
                            onPressed: _addNewProduct,
                            child: const Text("ADD PRODUCT TO STORE"),
                          ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Products list
            const Text(
              "CURRENT STORE PRODUCTS",
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1),
            ),
            const SizedBox(height: 12),
            _productsLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold))
                : _products.isEmpty
                    ? Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(border: AppTheme.getBorder()),
                        alignment: Alignment.center,
                        child: const Text("No products found in database."),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _products.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (ctx, idx) {
                          final p = _products[idx];
                          return Container(
                            decoration: BoxDecoration(
                              border: AppTheme.getBorder(),
                              color: AppTheme.white,
                            ),
                            child: ListTile(
                              leading: Image.network(
                                p.imageUrl,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 50,
                                  height: 50,
                                  color: AppTheme.grey,
                                  child: const Icon(Icons.image),
                                ),
                              ),
                              title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text("${p.category} • ₹${p.price.toStringAsFixed(2)}"),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () => _deleteProduct(p.id),
                              ),
                            ),
                          );
                        },
                      ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersTab() {
    return RefreshIndicator(
      onRefresh: () async {
        await _loadOrders();
      },
      color: AppTheme.primaryGold,
      child: _ordersLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold))
          : _orders.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(40),
                      decoration: BoxDecoration(border: AppTheme.getBorder()),
                      alignment: Alignment.center,
                      child: const Text("No customer orders found in system.", style: TextStyle(fontWeight: FontWeight.bold)),
                    )
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(20.0),
                  itemCount: _orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 20),
                  itemBuilder: (ctx, idx) {
                    final o = _orders[idx];
                    return Container(
                      decoration: AppTheme.goldenCardDecoration(color: AppTheme.white),
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "ORDER #${o.id}",
                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                              ),
                              _buildStatusBadge(o.status),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text("Date: ${o.createdAt}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          const Divider(color: AppTheme.black, thickness: 1.0),
                          const SizedBox(height: 8),
                          
                          // Customer Info
                          const Text("CUSTOMER DETAILS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.darkGold)),
                          Text("Name: ${o.customerName}"),
                          Text("Phone: ${o.contactPhone}"),
                          Text("Email: ${o.contactEmail}"),
                          Text("Shipping Address: ${o.shippingAddress}"),
                          const SizedBox(height: 16),
                          
                          // Order Items
                          const Text("ORDER ITEMS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.darkGold)),
                          const SizedBox(height: 4),
                          ...o.items.map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Text("${item.productName} (${item.category}) x ${item.quantity}")),
                                Text("₹${(item.price * item.quantity).toStringAsFixed(2)}"),
                              ],
                            ),
                          )).toList(),
                          const Divider(color: AppTheme.black),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("TOTAL AMOUNT", style: TextStyle(fontWeight: FontWeight.bold)),
                              Text("₹${o.totalAmount.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.darkGold)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          // Status Modifier Dropdown
                          Row(
                            children: [
                              const Text("Change Status: ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    border: AppTheme.getBorder(width: 1.0),
                                    color: AppTheme.white,
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: o.status,
                                      isExpanded: true,
                                      items: ['Pending', 'Shipped', 'Delivered', 'Cancelled']
                                          .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                                          .toList(),
                                      onChanged: (val) {
                                        if (val != null && val != o.status) {
                                          _updateStatus(o.id, val);
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg = Colors.grey[200]!;
    Color text = Colors.black;
    
    if (status == 'Pending') {
      bg = Colors.amber[100]!;
      text = Colors.amber[900]!;
    } else if (status == 'Shipped') {
      bg = Colors.blue[100]!;
      text = Colors.blue[900]!;
    } else if (status == 'Delivered') {
      bg = Colors.green[100]!;
      text = Colors.green[900]!;
    } else if (status == 'Cancelled') {
      bg = Colors.red[100]!;
      text = Colors.red[900]!;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        border: AppTheme.getBorder(width: 1.0),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: text, fontWeight: FontWeight.bold, fontSize: 11),
      ),
    );
  }
}

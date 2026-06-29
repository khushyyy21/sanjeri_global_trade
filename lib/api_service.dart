import 'dart:convert';
import 'package:http/http.dart' as http;
import 'config.dart';
import 'models.dart';

class ApiService {
  // User Authentication: Signup
  static Future<Map<String, dynamic>> signup(String name, String phone, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(Config.signupUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'phone': phone,
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {'status': 'error', 'message': 'Network error: Failed to connect to server.'};
    }
  }

  // User Authentication: Login
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(Config.loginUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {'status': 'error', 'message': 'Network error: Failed to connect to server.'};
    }
  }

  // Catalog: Fetch products (filter by Jeans, Shirt, T-shirt or All)
  static Future<List<Product>> fetchProducts({String category = 'All'}) async {
    try {
      final uri = Uri.parse('${Config.productsUrl}?category=$category');
      final response = await http.get(uri);
      
      final data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        final List list = data['products'] ?? [];
        return list.map((item) => Product.fromJson(item)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  // Catalog: Add product (Admin only)
  static Future<Map<String, dynamic>> addProduct(
    String name,
    String description,
    double price,
    String imageUrl,
    String category,
    String adminPin,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(Config.productsUrl),
        headers: {
          'Content-Type': 'application/json',
          'X-Admin-Pin': adminPin,
        },
        body: jsonEncode({
          'name': name,
          'description': description,
          'price': price,
          'image_url': imageUrl,
          'category': category,
        }),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {'status': 'error', 'message': 'Network error: Failed to connect.'};
    }
  }

  // Catalog: Delete product (Admin only)
  static Future<Map<String, dynamic>> deleteProduct(int productId, String adminPin) async {
    try {
      final response = await http.delete(
        Uri.parse('${Config.productsUrl}?id=$productId'),
        headers: {
          'X-Admin-Pin': adminPin,
        },
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {'status': 'error', 'message': 'Network error: Failed to connect.'};
    }
  }

  // Order Management: Checkout
  static Future<Map<String, dynamic>> createOrder({
    required int userId,
    required double totalAmount,
    required String shippingAddress,
    required String contactPhone,
    required String contactEmail,
    required List<CartItem> cartItems,
  }) async {
    try {
      final itemsJson = cartItems.map((item) => {
        'product_id': item.product.id,
        'quantity': item.quantity,
        'price': item.product.price,
      }).toList();

      final response = await http.post(
        Uri.parse(Config.ordersUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'total_amount': totalAmount,
          'shipping_address': shippingAddress,
          'contact_phone': contactPhone,
          'contact_email': contactEmail,
          'items': itemsJson,
        }),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {'status': 'error', 'message': 'Network error: Failed to connect to server.'};
    }
  }

  // Admin: Get all orders (Admin only, PIN required)
  static Future<List<OrderModel>> fetchAllOrders(String adminPin) async {
    try {
      final response = await http.get(
        Uri.parse(Config.ordersUrl),
        headers: {
          'X-Admin-Pin': adminPin,
        },
      );

      final data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        final List list = data['orders'] ?? [];
        return list.map((item) => OrderModel.fromJson(item)).toList();
      } else {
        throw Exception(data['message'] ?? 'Failed to fetch orders.');
      }
    } catch (e) {
      return [];
    }
  }

  // Admin: Update order status (Admin only, PIN required)
  static Future<Map<String, dynamic>> updateOrderStatus(
    int orderId,
    String status,
    String adminPin,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(Config.ordersUrl),
        headers: {
          'Content-Type': 'application/json',
          'X-Admin-Pin': adminPin,
        },
        body: jsonEncode({
          'action': 'update_status',
          'order_id': orderId,
          'status': status,
        }),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {'status': 'error', 'message': 'Network error: Failed to connect.'};
    }
  }

  // Admin: Verify PIN code
  static Future<Map<String, dynamic>> verifyAdminPin(String pin) async {
    try {
      final response = await http.post(
        Uri.parse(Config.verifyPinUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'pin': pin,
        }),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {'status': 'error', 'message': 'Network error: Failed to connect.'};
    }
  }
}

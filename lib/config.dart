import 'package:flutter/foundation.dart';

class Config {
  // Base URL for the PHP backend API.
  // When running on Android emulator, localhost is 10.0.2.2.
  // For Web or iOS Simulator, localhost is 127.0.0.1 (or localhost).
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost/sanjeri_backend';
    }
    
    // For mobile platforms, we check defaultTargetPlatform
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2/sanjeri_backend';
      case TargetPlatform.iOS:
        return 'http://localhost/sanjeri_backend';
      default:
        return 'http://localhost/sanjeri_backend';
    }
  }

  // Endpoints
  static String get signupUrl => '$baseUrl/signup.php';
  static String get loginUrl => '$baseUrl/login.php';
  static String get productsUrl => '$baseUrl/products.php';
  static String get ordersUrl => '$baseUrl/orders.php';
  static String get verifyPinUrl => '$baseUrl/verify_pin.php';
}

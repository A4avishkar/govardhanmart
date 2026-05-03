import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'Govardhan Mart';
  static const String appTagline = 'Average delivery: 20 mins';
  static const String appVersion = '1.0.0';
  
  // Colors
  static const Color primaryColor = Color(0xFF2E7D32); // Green
  static const Color secondaryColor = Color(0xFF4CAF50);
  static const Color accentColor = Color(0xFFFF9800); // Orange
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color surfaceColor = Colors.white;
  static const Color errorColor = Color(0xFFD32F2F);
  static const Color successColor = Color(0xFF388E3C);
  static const Color warningColor = Color(0xFFFFA000);
  static const Color textPrimaryColor = Color(0xFF212121);
  static const Color textSecondaryColor = Color(0xFF757575);
  static const Color dividerColor = Color(0xFFE0E0E0);
  
  // Text Styles
  static const TextStyle headingStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: textPrimaryColor,
  );
  
  static const TextStyle subheadingStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textPrimaryColor,
  );
  
  static const TextStyle bodyStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: textPrimaryColor,
  );
  
  static const TextStyle captionStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: textSecondaryColor,
  );
  
  // Spacing
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;
  
  // Border Radius
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  
  // Animation Duration
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration splashDuration = Duration(seconds: 3);
  
  // API Endpoints (for future use)
  static const String baseUrl = 'https://api.govardhanmart.com';
  static const String apiVersion = '/v1';
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String productsCollection = 'products';
  static const String categoriesCollection = 'categories';
  static const String ordersCollection = 'orders';
  static const String cartCollection = 'cart';
  static const String addressesCollection = 'addresses';
  static const String supportCollection = 'support';
  static const String promoCollection = 'promo_codes';
  static const String carouselsCollection = 'carousels';
  
  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userDataKey = 'user_data';
  static const String cartDataKey = 'cart_data';
  static const String languageKey = 'language';
  static const String themeKey = 'theme';
  
  // Payment
  static const String razorpayKey = 'rzp_test_YOUR_KEY_HERE'; // Replace with actual key
  
  // Maps
  
  // Store Location
  static const double storeLatitude = 28.6139; // Default to Delhi
  static const double storeLongitude = 77.2090;
  static const String storeAddress = 'Govardhan Mart, Main Street, Delhi, India';
  static const String storePhone = '+91-9876543210';
  static const String storeEmail = 'info@govardhanmart.com';
  
  // Delivery
  static const int deliveryTimeMinutes = 20;
  static const double deliveryRadiusKm = 10.0;
  static const double deliveryCharge = 0.0;
  static const double minimumOrderAmount = 0.0;
  
  // Categories
  static const List<String> productCategories = [
    'Grains & Rice',
    'Pulses',
    'Oil & Ghee',
    'Snacks',
    'Beverages',
    'Bakery',
    'Dairy',
    'Fruits & Vegetables',
    'Personal Care',
    'Baby Care',
    'Household',
    'Stationery',
    'Spices',
    'Frozen Foods',
    'Condiments',
  ];
  
  // Order Status
  static const String orderPending = 'Pending';
  static const String orderConfirmed = 'Confirmed';
  static const String orderPreparing = 'Processing';
  static const String orderOutForDelivery = 'Out For Delivery';
  static const String orderDelivered = 'Delivered';
  static const String orderCancelled = 'Cancelled';
  
  // Payment Methods
  static const String cashOnDelivery = 'cash_on_delivery';
  static const String onlinePayment = 'online_payment';
  
  // User Roles
  static const String userRole = 'user';
  static const String adminRole = 'admin';
  
  // Support Categories
  static const List<String> supportCategories = [
    'Order Issue',
    'Payment Problem',
    'Delivery Problem',
    'Product Quality',
    'App Technical Issue',
    'Other',
  ];
} 
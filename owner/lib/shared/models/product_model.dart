import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final String subcategory;
  final double price;
  final double? originalPrice;
  final double? discountPercentage;
  final String imageUrl;
  final List<String> additionalImages;
  final String unit; // kg, g, l, ml, pieces, etc.
  final double stockQuantity;
  final bool isAvailable;
  final bool isFeatured;
  final bool isOnSale;
  final double rating;
  final int reviewCount;
  final List<String> tags;
  final Map<String, dynamic> specifications;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String brand;
  final String? barcode;
  final bool isOrganic;
  final bool isGlutenFree;
  final bool isVegan;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.subcategory,
    required this.price,
    this.originalPrice,
    this.discountPercentage,
    required this.imageUrl,
    this.additionalImages = const [],
    required this.unit,
    required this.stockQuantity,
    this.isAvailable = true,
    this.isFeatured = false,
    this.isOnSale = false,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.tags = const [],
    this.specifications = const {},
    required this.createdAt,
    required this.updatedAt,
    this.brand = '',
    this.barcode,
    this.isOrganic = false,
    this.isGlutenFree = false,
    this.isVegan = false,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.parse(value);
      return DateTime.now();
    }

    return ProductModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      subcategory: json['subcategory'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      originalPrice: json['originalPrice']?.toDouble(),
      discountPercentage: json['discountPercentage']?.toDouble(),
      imageUrl: json['imageUrl'] ?? '',
      additionalImages: List<String>.from(json['additionalImages'] ?? []),
      unit: json['unit'] ?? '',
      stockQuantity: (json['stockQuantity'] ?? 0.0).toDouble(),
      isAvailable: json['isAvailable'] ?? true,
      isFeatured: json['isFeatured'] ?? false,
      isOnSale: json['isOnSale'] ?? false,
      rating: (json['rating'] ?? 0.0).toDouble(),
      reviewCount: json['reviewCount'] ?? 0,
      tags: List<String>.from(json['tags'] ?? []),
      specifications: Map<String, dynamic>.from(json['specifications'] ?? {}),
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'subcategory': subcategory,
      'price': price,
      'originalPrice': originalPrice,
      'discountPercentage': discountPercentage,
      'imageUrl': imageUrl,
      'additionalImages': additionalImages,
      'unit': unit,
      'stockQuantity': stockQuantity,
      'isAvailable': isAvailable,
      'isFeatured': isFeatured,
      'isOnSale': isOnSale,
      'rating': rating,
      'reviewCount': reviewCount,
      'tags': tags,
      'specifications': specifications,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'brand': brand,
      'barcode': barcode,
      'isOrganic': isOrganic,
      'isGlutenFree': isGlutenFree,
      'isVegan': isVegan,
    };
  }

  double get discountedPrice {
    if (originalPrice != null && discountPercentage != null) {
      return originalPrice! - (originalPrice! * discountPercentage! / 100);
    }
    return price;
  }

  bool get hasDiscount => originalPrice != null && discountPercentage != null && discountPercentage! > 0;

  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    String? subcategory,
    double? price,
    double? originalPrice,
    double? discountPercentage,
    String? imageUrl,
    List<String>? additionalImages,
    String? unit,
    double? stockQuantity,
    bool? isAvailable,
    bool? isFeatured,
    bool? isOnSale,
    double? rating,
    int? reviewCount,
    List<String>? tags,
    Map<String, dynamic>? specifications,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? brand,
    String? barcode,
    bool? isOrganic,
    bool? isGlutenFree,
    bool? isVegan,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      imageUrl: imageUrl ?? this.imageUrl,
      additionalImages: additionalImages ?? this.additionalImages,
      unit: unit ?? this.unit,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      isAvailable: isAvailable ?? this.isAvailable,
      isFeatured: isFeatured ?? this.isFeatured,
      isOnSale: isOnSale ?? this.isOnSale,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      tags: tags ?? this.tags,
      specifications: specifications ?? this.specifications,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      brand: brand ?? this.brand,
      barcode: barcode ?? this.barcode,
      isOrganic: isOrganic ?? this.isOrganic,
      isGlutenFree: isGlutenFree ?? this.isGlutenFree,
      isVegan: isVegan ?? this.isVegan,
    );
  }

  @override
  String toString() {
    return 'ProductModel(id: $id, name: $name, category: $category, price: $price)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
} 
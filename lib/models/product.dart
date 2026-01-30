class Variant {
  final String id;
  final String size;
  final String color;
  final double price;
  final int stock;
  final String? sku;

  Variant({
    required this.id,
    required this.size,
    required this.color,
    required this.price,
    required this.stock,
    this.sku,
  });

  factory Variant.fromJson(Map<String, dynamic> json) {
    return Variant(
      id: json['_id'] ?? json['id'] ?? '',
      size: json['size'] ?? '',
      color: json['color'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      stock: json['stock'] ?? 0,
      sku: json['sku'],
    );
  }
}

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String? brand;
  final String? category; 
  final String? categoryId;
  final String? status;
  final bool? isFeatured;
  final bool? isTrending;
  final List<String> images;
  final List<String>? sizes;
  final List<String>? colors;
  final String? imageUrl;
  final List<Variant>? variants;
  final List<double>? ratings;
  final String? address;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.brand,
    this.category,
    this.categoryId,
    this.status,
    this.isFeatured,
    this.isTrending,
    this.images = const [],
    this.sizes,
    this.colors,
    this.imageUrl,
    this.variants,
    this.ratings,
    this.address,
  });

  
String get effectiveImageUrl {
  
  if (images.isNotEmpty && images.first.trim().isNotEmpty) {
    return images.first;
  }

  if (imageUrl != null && imageUrl!.trim().isNotEmpty) {
    return imageUrl!;
  }

  return 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';
}


  Product copyWith({
    String? name,
    String? description,
    double? price,
    String? brand,
    String? category,
    String? categoryId,
    String? status,
    bool? isFeatured,
    bool? isTrending,
    List<String>? images,
    List<String>? sizes,
    List<String>? colors,
    String? imageUrl,
    List<Variant>? variants,
    List<double>? ratings,
    String? address,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      categoryId: categoryId ?? this.categoryId,
      status: status ?? this.status,
      isFeatured: isFeatured ?? this.isFeatured,
      isTrending: isTrending ?? this.isTrending,
      images: images ?? this.images,
      sizes: sizes ?? this.sizes,
      colors: colors ?? this.colors,
      imageUrl: imageUrl ?? this.imageUrl,
      variants: variants ?? this.variants,
      ratings: ratings ?? this.ratings,
      address: address ?? this.address,
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      brand: json['brand'],
      categoryId: json['categoryId'],
      status: json['status'],
      isFeatured: json['isFeatured'],
      isTrending: json['isTrending'],
      images: _parseStringList(json['images']),
      sizes: _parseStringList(json['sizes']),
      colors: _parseStringList(json['colors']),
      imageUrl: json['imageUrl'],
      variants: (json['variants'] as List?)
          ?.map((e) => Variant.fromJson(e as Map<String, dynamic>))
          .toList(),
      ratings: (json['ratings'] as List?)?.map((e) => (e as num).toDouble()).toList(),
      address: json['address'],
    );
  }

  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return [];
  }
}

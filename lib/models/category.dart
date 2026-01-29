class Category {
  final String id;
  final String name;
  final String? description;
  final String? imageUrl;
  final String? subtitle;
  final int? sortOrder;
  final bool? isActive;

  Category({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    this.subtitle,
    this.sortOrder,
    this.isActive,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      imageUrl: json['image_url'],
      sortOrder: json['sort_order'],
      isActive: json['is_active'], 
    );
  }
}
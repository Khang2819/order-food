class CategoryModel {
  final String id;
  final String mongoId;
  final String slug;
  final String name;
  final String icon;

  const CategoryModel({
    required this.id,
    this.mongoId = '',
    this.slug = '',
    required this.name,
    required this.icon,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final rawMongoId = (json['_id'] ?? json['id'] ?? '').toString();
    final rawSlug = (json['slug'] ?? '').toString();
    return CategoryModel(
      id: (json['slug'] ?? json['id'] ?? json['_id'] ?? '').toString(),
      mongoId: rawMongoId,
      slug: rawSlug.isNotEmpty ? rawSlug : rawMongoId,
      name: (json['name'] ?? '').toString(),
      icon: (json['icon'] ?? '🍽️').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mongoId': mongoId,
      'slug': slug,
      'name': name,
      'icon': icon,
    };
  }
}

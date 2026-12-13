class Produk {
  const Produk({
    required this.id,
    required this.pedagangId,
    required this.pasarId,
    required this.name,
    required this.category,
    required this.priceRange,
    required this.description,
    required this.imageUrl,
  });

  final String id;
  final String pedagangId;
  final String pasarId;
  final String name;
  final String category;
  final String priceRange;
  final String description;
  final String imageUrl;

  factory Produk.fromJson(Map<String, dynamic> json) {
    return Produk(
      id: json['id'] as String,
      pedagangId: json['pedagangId'] as String,
      pasarId: json['pasarId'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      priceRange: json['priceRange'] as String,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'pedagangId': pedagangId,
    'pasarId': pasarId,
    'name': name,
    'category': category,
    'priceRange': priceRange,
    'description': description,
    'imageUrl': imageUrl,
  };

  Produk copyWith({
    String? id,
    String? pedagangId,
    String? pasarId,
    String? name,
    String? category,
    String? priceRange,
    String? description,
    String? imageUrl,
  }) {
    return Produk(
      id: id ?? this.id,
      pedagangId: pedagangId ?? this.pedagangId,
      pasarId: pasarId ?? this.pasarId,
      name: name ?? this.name,
      category: category ?? this.category,
      priceRange: priceRange ?? this.priceRange,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

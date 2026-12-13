class Pedagang {
  const Pedagang({
    required this.id,
    required this.pasarId,
    required this.name,
    required this.stallName,
    required this.stallLocation,
    required this.category,
    required this.ownerEmail,
  });

  final String id;
  final String pasarId;
  final String name;
  final String stallName;
  final String stallLocation;
  final String category;
  final String ownerEmail;

  factory Pedagang.fromJson(Map<String, dynamic> json) {
    return Pedagang(
      id: json['id'] as String,
      pasarId: json['pasarId'] as String,
      name: json['name'] as String,
      stallName: json['stallName'] as String,
      stallLocation: json['stallLocation'] as String,
      category: json['category'] as String,
      ownerEmail: json['ownerEmail'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'pasarId': pasarId,
    'name': name,
    'stallName': stallName,
    'stallLocation': stallLocation,
    'category': category,
    'ownerEmail': ownerEmail,
  };

  Pedagang copyWith({
    String? id,
    String? pasarId,
    String? name,
    String? stallName,
    String? stallLocation,
    String? category,
    String? ownerEmail,
  }) {
    return Pedagang(
      id: id ?? this.id,
      pasarId: pasarId ?? this.pasarId,
      name: name ?? this.name,
      stallName: stallName ?? this.stallName,
      stallLocation: stallLocation ?? this.stallLocation,
      category: category ?? this.category,
      ownerEmail: ownerEmail ?? this.ownerEmail,
    );
  }
}

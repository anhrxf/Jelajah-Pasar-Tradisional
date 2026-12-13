class Pasar {
  const Pasar({
    required this.id,
    required this.name,
    required this.location,
    required this.city,
    required this.operationalHours,
    required this.history,
    required this.activities,
    required this.specialties,
    required this.imageUrl,
    required this.galleryUrls,
    required this.mapsQuery,
  });

  final String id;
  final String name;
  final String location;
  final String city;
  final String operationalHours;
  final String history;
  final String activities;
  final List<String> specialties;
  final String imageUrl;
  final List<String> galleryUrls;
  final String mapsQuery;

  factory Pasar.fromJson(Map<String, dynamic> json) {
    return Pasar(
      id: json['id'] as String,
      name: json['name'] as String,
      location: json['location'] as String,
      city: json['city'] as String,
      operationalHours: json['operationalHours'] as String,
      history: json['history'] as String,
      activities: json['activities'] as String,
      specialties: List<String>.from(json['specialties'] as List),
      imageUrl: json['imageUrl'] as String,
      galleryUrls: List<String>.from(json['galleryUrls'] as List),
      mapsQuery: json['mapsQuery'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'location': location,
    'city': city,
    'operationalHours': operationalHours,
    'history': history,
    'activities': activities,
    'specialties': specialties,
    'imageUrl': imageUrl,
    'galleryUrls': galleryUrls,
    'mapsQuery': mapsQuery,
  };

  Pasar copyWith({
    String? id,
    String? name,
    String? location,
    String? city,
    String? operationalHours,
    String? history,
    String? activities,
    List<String>? specialties,
    String? imageUrl,
    List<String>? galleryUrls,
    String? mapsQuery,
  }) {
    return Pasar(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      city: city ?? this.city,
      operationalHours: operationalHours ?? this.operationalHours,
      history: history ?? this.history,
      activities: activities ?? this.activities,
      specialties: specialties ?? this.specialties,
      imageUrl: imageUrl ?? this.imageUrl,
      galleryUrls: galleryUrls ?? this.galleryUrls,
      mapsQuery: mapsQuery ?? this.mapsQuery,
    );
  }
}

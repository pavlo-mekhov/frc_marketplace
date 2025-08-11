class Listing {
  final String id;
  final String title;
  final String description;
  final double price;
  final DateTime datePosted;
  final String area;
  final double latitude;
  final double longitude;
  final List<String> images;

  Listing({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.datePosted,
    required this.area,
    required this.latitude,
    required this.longitude,
    required this.images,
  });

  factory Listing.fromJson(Map<String, dynamic> json) {
    final imgs = <String>[];
    for (var i = 1; i <= 5; i++) {
      final key = 'image${i}_url';
      if (json.containsKey(key) && (json[key] as String).isNotEmpty) {
        imgs.add(json[key]);
      }
    }

    return Listing(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      price: double.tryParse(json['price'].toString()) ?? 0,
      datePosted: DateTime.tryParse(json['date_posted']) ?? DateTime.now(),
      area: json['area'] ?? '',
      latitude: double.tryParse(json['latitude'].toString()) ?? 0,
      longitude: double.tryParse(json['longitude'].toString()) ?? 0,
      images: imgs,
    );
  }
}
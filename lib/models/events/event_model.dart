class Event {
  final String id;
  final String title;
  final String imageUrl;
  final DateTime date;
  final String time;
  final String location;
  final String venue;
  final double minPrice;
  final double maxPrice;
  final String category; // "Games", "Concerts", "Workshops", etc.

  Event({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.date,
    required this.time,
    required this.location,
    required this.venue,
    required this.minPrice,
    required this.maxPrice,
    required this.category,
  });

  // Factory constructor to create Event from API JSON
  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'],
      title: json['title'],
      imageUrl: json['image_url'],
      date: DateTime.parse(json['date']),
      time: json['time'],
      location: json['location'],
      venue: json['venue'],
      minPrice: json['min_price'].toDouble(),
      maxPrice: json['max_price'].toDouble(),
      category: json['category'],
    );
  }
}

class BannerSlide {
  final String id;
  final String imageUrl;
  final String? redirectUrl;

  BannerSlide({
    required this.id,
    required this.imageUrl,
    this.redirectUrl,
  });

  // Factory constructor to create BannerSlide from API JSON
  factory BannerSlide.fromJson(Map<String, dynamic> json) {
    return BannerSlide(
      id: json['id'],
      imageUrl: json['image_url'],
      redirectUrl: json['redirect_url'],
    );
  }
}
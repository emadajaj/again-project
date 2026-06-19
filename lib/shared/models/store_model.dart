class StoreModel {
  final String id;
  final String name;
  final String category;
  final String neighborhood;
  final String city;
  final double distanceMeters;
  final int ticketsPer1000SYP;
  final bool isOpen;
  final int totalTicketsIssued;
  final int activePlayers;
  final String? logoUrl;
  final double rating;

  StoreModel({
    required this.id,
    required this.name,
    required this.category,
    required this.neighborhood,
    required this.city,
    required this.distanceMeters,
    required this.ticketsPer1000SYP,
    required this.isOpen,
    required this.totalTicketsIssued,
    required this.activePlayers,
    this.logoUrl,
    required this.rating,
  });

  String get distanceLabel {
    if (distanceMeters < 1000) {
      return '${distanceMeters.toInt()} متر';
    } else {
      final km = (distanceMeters / 1000).toStringAsFixed(1);
      return '$km كم';
    }
  }

  String get categoryLabel {
    switch (category) {
      case 'grocery':
        return 'بقالة';
      case 'bakery':
        return 'مخبز';
      case 'butcher':
        return 'جزارة';
      case 'dairy':
        return 'ألبان';
      case 'electronics':
        return 'إلكترونيات';
      default:
        return category;
    }
  }

  String get initials => name.isNotEmpty ? name[0] : 'م';

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    return StoreModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      neighborhood: json['neighborhood'] as String,
      city: json['city'] as String,
      distanceMeters: (json['distanceMeters'] as num).toDouble(),
      ticketsPer1000SYP: json['ticketsPer1000SYP'] as int,
      isOpen: json['isOpen'] as bool,
      totalTicketsIssued: json['totalTicketsIssued'] as int,
      activePlayers: json['activePlayers'] as int,
      logoUrl: json['logoUrl'] as String?,
      rating: (json['rating'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'neighborhood': neighborhood,
      'city': city,
      'distanceMeters': distanceMeters,
      'ticketsPer1000SYP': ticketsPer1000SYP,
      'isOpen': isOpen,
      'totalTicketsIssued': totalTicketsIssued,
      'activePlayers': activePlayers,
      'logoUrl': logoUrl,
      'rating': rating,
    };
  }
}

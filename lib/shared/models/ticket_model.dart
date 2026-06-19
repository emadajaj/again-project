class TicketTransaction {
  final String id;
  final String storeId;
  final String storeName;
  final String storeCategory;
  final int ticketsChange;
  final DateTime timestamp;
  final String type;

  TicketTransaction({
    required this.id,
    required this.storeId,
    required this.storeName,
    required this.storeCategory,
    required this.ticketsChange,
    required this.timestamp,
    required this.type,
  });

  bool get isEarned => ticketsChange > 0;

  String get relativeTime {
    final now = DateTime.now();
    final diff = now.difference(timestamp);
    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        return 'منذ ${diff.inMinutes} دقيقة';
      }
      return 'منذ ${diff.inHours} ساعات';
    } else if (diff.inDays == 1) {
      return 'أمس';
    } else {
      return 'منذ ${diff.inDays} أيام';
    }
  }

  String get storeInitials => storeName.isNotEmpty ? storeName[0] : 'م';

  factory TicketTransaction.fromJson(Map<String, dynamic> json) {
    return TicketTransaction(
      id: json['id'] as String,
      storeId: json['storeId'] as String,
      storeName: json['storeName'] as String,
      storeCategory: json['storeCategory'] as String,
      ticketsChange: json['ticketsChange'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
      type: json['type'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'storeId': storeId,
      'storeName': storeName,
      'storeCategory': storeCategory,
      'ticketsChange': ticketsChange,
      'timestamp': timestamp.toIso8601String(),
      'type': type,
    };
  }
}

class LeaderboardEntry {
  final int rank;
  final String userId;
  final String displayName;
  final String city;
  final int ticketCount;
  final String avatarLetter;

  LeaderboardEntry({
    required this.rank,
    required this.userId,
    required this.displayName,
    required this.city,
    required this.ticketCount,
    required this.avatarLetter,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      rank: json['rank'] as int,
      userId: json['userId'] as String,
      displayName: json['displayName'] as String,
      city: json['city'] as String,
      ticketCount: json['ticketCount'] as int,
      avatarLetter: json['avatarLetter'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rank': rank,
      'userId': userId,
      'displayName': displayName,
      'city': city,
      'ticketCount': ticketCount,
      'avatarLetter': avatarLetter,
    };
  }
}

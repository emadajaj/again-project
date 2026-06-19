class UserModel {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String neighborhood;
  final String city;
  final int ticketBalance;
  final int totalTicketsEarned;
  final int rank;
  final String level;
  final DateTime createdAt;
  final String uniqueQrToken;
  final DateTime qrTokenExpiry;

  UserModel({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.neighborhood,
    required this.city,
    required this.ticketBalance,
    required this.totalTicketsEarned,
    required this.rank,
    required this.level,
    required this.createdAt,
    required this.uniqueQrToken,
    required this.qrTokenExpiry,
  });

  String get displayName => fullName;
  String get initials => fullName.isNotEmpty ? fullName[0] : 'أ';

  UserModel copyWith({
    String? id,
    String? fullName,
    String? phoneNumber,
    String? neighborhood,
    String? city,
    int? ticketBalance,
    int? totalTicketsEarned,
    int? rank,
    String? level,
    DateTime? createdAt,
    String? uniqueQrToken,
    DateTime? qrTokenExpiry,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      neighborhood: neighborhood ?? this.neighborhood,
      city: city ?? this.city,
      ticketBalance: ticketBalance ?? this.ticketBalance,
      totalTicketsEarned: totalTicketsEarned ?? this.totalTicketsEarned,
      rank: rank ?? this.rank,
      level: level ?? this.level,
      createdAt: createdAt ?? this.createdAt,
      uniqueQrToken: uniqueQrToken ?? this.uniqueQrToken,
      qrTokenExpiry: qrTokenExpiry ?? this.qrTokenExpiry,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      neighborhood: json['neighborhood'] as String,
      city: json['city'] as String,
      ticketBalance: json['ticketBalance'] as int,
      totalTicketsEarned: json['totalTicketsEarned'] as int,
      rank: json['rank'] as int,
      level: json['level'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      uniqueQrToken: json['uniqueQrToken'] as String,
      qrTokenExpiry: DateTime.parse(json['qrTokenExpiry'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'neighborhood': neighborhood,
      'city': city,
      'ticketBalance': ticketBalance,
      'totalTicketsEarned': totalTicketsEarned,
      'rank': rank,
      'level': level,
      'createdAt': createdAt.toIso8601String(),
      'uniqueQrToken': uniqueQrToken,
      'qrTokenExpiry': qrTokenExpiry.toIso8601String(),
    };
  }
}

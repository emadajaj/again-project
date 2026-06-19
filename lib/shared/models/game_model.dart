import 'package:flutter/material.dart';

class TopPlayer {
  final String playerName;
  final int score;
  final String prize;

  TopPlayer({
    required this.playerName,
    required this.score,
    required this.prize,
  });

  factory TopPlayer.fromJson(Map<String, dynamic> json) {
    return TopPlayer(
      playerName: json['playerName'] as String,
      score: json['score'] as int,
      prize: json['prize'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'playerName': playerName,
      'score': score,
      'prize': prize,
    };
  }
}

class GameModel {
  final String id;
  final String nameAr;
  final String descriptionAr;
  final String mode;
  final int ticketCost;
  final String emoji;
  final List<int> gradientColors;
  final bool isTimeLimited;
  final TimeOfDay? windowStart;
  final TimeOfDay? windowEnd;
  final bool isLive;
  final int currentParticipants;
  final int maxParticipants;
  final TopPlayer topPlayer;
  final int prizePoolValue;

  GameModel({
    required this.id,
    required this.nameAr,
    required this.descriptionAr,
    required this.mode,
    required this.ticketCost,
    required this.emoji,
    required this.gradientColors,
    this.isTimeLimited = false,
    this.windowStart,
    this.windowEnd,
    this.isLive = false,
    this.currentParticipants = 0,
    this.maxParticipants = 100,
    required this.topPlayer,
    required this.prizePoolValue,
  });

  bool get isCrowdRace => mode == 'crowd_race';
  bool get isDailyFree => mode == 'daily_free';
  bool get isFree => ticketCost == 0;

  factory GameModel.fromJson(Map<String, dynamic> json) {
    return GameModel(
      id: json['id'] as String,
      nameAr: json['nameAr'] as String,
      descriptionAr: json['descriptionAr'] as String,
      mode: json['mode'] as String,
      ticketCost: json['ticketCost'] as int,
      emoji: json['emoji'] as String,
      gradientColors: List<int>.from(json['gradientColors'] as List),
      isTimeLimited: json['isTimeLimited'] as bool? ?? false,
      isLive: json['isLive'] as bool? ?? false,
      currentParticipants: json['currentParticipants'] as int? ?? 0,
      maxParticipants: json['maxParticipants'] as int? ?? 100,
      topPlayer: TopPlayer.fromJson(json['topPlayer'] as Map<String, dynamic>),
      prizePoolValue: json['prizePoolValue'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nameAr': nameAr,
      'descriptionAr': descriptionAr,
      'mode': mode,
      'ticketCost': ticketCost,
      'emoji': emoji,
      'gradientColors': gradientColors,
      'isTimeLimited': isTimeLimited,
      'isLive': isLive,
      'currentParticipants': currentParticipants,
      'maxParticipants': maxParticipants,
      'topPlayer': topPlayer.toJson(),
      'prizePoolValue': prizePoolValue,
    };
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'leaderboard_entry.g.dart';

@JsonSerializable()
class LeaderboardEntry extends Equatable {
  final String id;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final int xp;
  final int level;
  final int score;
  final int rank;

  final String? category;

  final String timePeriod;

  const LeaderboardEntry({
    required this.id,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    this.xp = 0,
    this.level = 1,
    this.score = 0,
    this.rank = 0,
    this.category,
    this.timePeriod = 'global',
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      _$LeaderboardEntryFromJson(json);

  Map<String, dynamic> toJson() => _$LeaderboardEntryToJson(this);

  static LeaderboardEntry? fromFirestore(
      DocumentSnapshot<Map<String, dynamic>>? doc) {
    if (doc == null || !doc.exists) return null;
    return LeaderboardEntry.fromJson(doc.data()!);
  }

  Map<String, dynamic> toFirestore() => toJson();

  @override
  List<Object?> get props => [
        id,
        userId,
        userName,
        userPhotoUrl,
        xp,
        level,
        score,
        rank,
        category,
        timePeriod,
      ];
}

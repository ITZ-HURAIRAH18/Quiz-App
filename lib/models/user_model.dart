import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'user_settings.dart';

part 'user_model.g.dart';

@JsonSerializable(explicitToJson: true)
class UserModel extends Equatable {
  final String uid;
  final String? name;
  final String? email;
  final String? photoUrl;
  final int xp;
  final int level;
  final int streak;

  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? createdAt;

  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? lastLogin;

  final List<String> badges;
  final int completedQuizzes;
  final double averageScore;
  final int totalCorrect;
  final int totalWrong;
  final UserSettings? settings;

  const UserModel({
    required this.uid,
    this.name,
    this.email,
    this.photoUrl,
    this.xp = 0,
    this.level = 1,
    this.streak = 0,
    this.createdAt,
    this.lastLogin,
    this.badges = const [],
    this.completedQuizzes = 0,
    this.averageScore = 0.0,
    this.totalCorrect = 0,
    this.totalWrong = 0,
    this.settings,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  static UserModel? fromFirestore(DocumentSnapshot<Map<String, dynamic>>? doc) {
    if (doc == null || !doc.exists) return null;
    return UserModel.fromJson(doc.data()!);
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    if (json['createdAt'] != null) {
      json['createdAt'] = Timestamp.fromDate(
        DateTime.parse(json['createdAt'] as String),
      );
    }
    if (json['lastLogin'] != null) {
      json['lastLogin'] = Timestamp.fromDate(
        DateTime.parse(json['lastLogin'] as String),
      );
    }
    return json;
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? photoUrl,
    int? xp,
    int? level,
    int? streak,
    DateTime? createdAt,
    DateTime? lastLogin,
    List<String>? badges,
    int? completedQuizzes,
    double? averageScore,
    int? totalCorrect,
    int? totalWrong,
    UserSettings? settings,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      streak: streak ?? this.streak,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      badges: badges ?? this.badges,
      completedQuizzes: completedQuizzes ?? this.completedQuizzes,
      averageScore: averageScore ?? this.averageScore,
      totalCorrect: totalCorrect ?? this.totalCorrect,
      totalWrong: totalWrong ?? this.totalWrong,
      settings: settings ?? this.settings,
    );
  }

  static DateTime? _dateTimeFromJson(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.parse(value);
    if (value is DateTime) return value;
    return null;
  }

  static String? _dateTimeToJson(DateTime? date) {
    return date?.toIso8601String();
  }

  @override
  List<Object?> get props => [
        uid,
        name,
        email,
        photoUrl,
        xp,
        level,
        streak,
        createdAt,
        lastLogin,
        badges,
        completedQuizzes,
        averageScore,
        totalCorrect,
        totalWrong,
        settings,
      ];
}

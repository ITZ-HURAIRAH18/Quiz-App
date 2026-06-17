import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'badge_model.g.dart';

@JsonSerializable()
class BadgeModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final String icon;
  final String requirement;
  final int requirementValue;
  final int xpReward;

  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? unlockedAt;

  final bool isUnlocked;

  const BadgeModel({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.requirement,
    this.requirementValue = 0,
    this.xpReward = 0,
    this.unlockedAt,
    this.isUnlocked = false,
  });

  factory BadgeModel.fromJson(Map<String, dynamic> json) =>
      _$BadgeModelFromJson(json);

  Map<String, dynamic> toJson() => _$BadgeModelToJson(this);

  static BadgeModel? fromFirestore(DocumentSnapshot<Map<String, dynamic>>? doc) {
    if (doc == null || !doc.exists) return null;
    return BadgeModel.fromJson(doc.data()!);
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    if (json['unlockedAt'] != null) {
      json['unlockedAt'] = Timestamp.fromDate(
        DateTime.parse(json['unlockedAt'] as String),
      );
    }
    return json;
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
        id,
        name,
        description,
        icon,
        requirement,
        requirementValue,
        xpReward,
        unlockedAt,
        isUnlocked,
      ];
}

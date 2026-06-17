import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_model.g.dart';

@JsonSerializable()
class NotificationModel extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type;

  final Map<String, dynamic>? data;

  final bool isRead;

  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? createdAt;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.type = 'system',
    this.data,
    this.isRead = false,
    this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationModelToJson(this);

  static NotificationModel? fromFirestore(
      DocumentSnapshot<Map<String, dynamic>>? doc) {
    if (doc == null || !doc.exists) return null;
    return NotificationModel.fromJson(doc.data()!);
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    if (json['createdAt'] != null) {
      json['createdAt'] = Timestamp.fromDate(
        DateTime.parse(json['createdAt'] as String),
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
        userId,
        title,
        body,
        type,
        data,
        isRead,
        createdAt,
      ];
}

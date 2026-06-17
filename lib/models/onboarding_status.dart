import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'onboarding_status.g.dart';

@JsonSerializable()
class OnboardingStatus extends Equatable {
  final bool isCompleted;
  final List<int> completedScreens;
  final int lastScreen;

  const OnboardingStatus({
    this.isCompleted = false,
    this.completedScreens = const [],
    this.lastScreen = 0,
  });

  factory OnboardingStatus.fromJson(Map<String, dynamic> json) =>
      _$OnboardingStatusFromJson(json);

  Map<String, dynamic> toJson() => _$OnboardingStatusToJson(this);

  OnboardingStatus copyWith({
    bool? isCompleted,
    List<int>? completedScreens,
    int? lastScreen,
  }) {
    return OnboardingStatus(
      isCompleted: isCompleted ?? this.isCompleted,
      completedScreens: completedScreens ?? this.completedScreens,
      lastScreen: lastScreen ?? this.lastScreen,
    );
  }

  @override
  List<Object?> get props => [isCompleted, completedScreens, lastScreen];
}

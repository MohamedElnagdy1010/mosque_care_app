import '../../domain/entities/public_need.dart';

enum PublicNeedsStatus { initial, loading, success, failure }

class PublicNeedsState {
  const PublicNeedsState({
    this.status = PublicNeedsStatus.initial,
    this.needs = const [],
    this.errorMessage,
  });

  final PublicNeedsStatus status;
  final List<PublicNeed> needs;
  final String? errorMessage;

  List<PublicNeed> get activeNeeds =>
      needs.where((need) => need.isActive).toList();

  List<PublicNeed> get priorityNeeds =>
      needs.where((need) => need.isHighPriority).toList();

  List<PublicNeed> get completedNeeds =>
      needs.where((need) => need.isCompleted).toList();
}

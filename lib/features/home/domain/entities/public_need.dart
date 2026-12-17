class PublicNeed {
  const PublicNeed({
    required this.id,
    required this.name,
    required this.mosqueId,
    required this.mosqueName,
    required this.category,
    required this.group,
    required this.itemKey,
    required this.status,
    required this.priority,
    required this.statusLabel,
    required this.priorityLabel,
    required this.notes,
    this.photoUrl,
  });

  final int id;
  final String name;
  final int mosqueId;
  final String mosqueName;

  final String category;
  final String group;
  final String itemKey;

  final String status;
  final String priority;

  final String statusLabel;
  final String priorityLabel;

  final String notes;
  final String? photoUrl;

  bool get isCompleted => status == 'completed';

  bool get isActive => status == 'under_review' || status == 'in_progress';

  bool get isHighPriority => priority == 'high' && isActive;
}

import 'package:hive_flutter/hive_flutter.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  bool isCompleted;

  @HiveField(2)
  DateTime createdAt;

  @HiveField(3)
  DateTime? completedAt;

  @HiveField(4)
  int priority; // 0 = low, 1 = medium, 2 = high

  Task({
    required this.title,
    this.isCompleted = false,
    DateTime? createdAt,
    this.completedAt,
    this.priority = 0,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convert to/from List for backward compatibility
  List<dynamic> toList() => [title, isCompleted];

  static Task fromList(List<dynamic> list) {
    return Task(title: list[0] as String, isCompleted: list[1] as bool);
  }

  @override
  String toString() => 'Task(title: $title, completed: $isCompleted)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Task &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          isCompleted == other.isCompleted;

  @override
  int get hashCode => title.hashCode ^ isCompleted.hashCode;
}

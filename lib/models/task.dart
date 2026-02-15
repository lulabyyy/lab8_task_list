import 'package:flutter/material.dart';

// Priority enum สำหรับระดับความสำคัญ
enum Priority { high, medium, low }

// Task Model
class Task {
  final String id;
  String title;
  String description;
  String category; // เช่น "Work", "Personal", "Shopping"
  Priority priority;
  bool isCompleted;
  bool isFavorite;
  final DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.category = 'Work',
    this.priority = Priority.medium,
    this.isCompleted = false,
    this.isFavorite = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Factory สำหรับสร้าง Task ใหม่พร้อม unique ID
  factory Task.create({
    required String title,
    String description = '',
    String category = 'Work',
    Priority priority = Priority.medium,
  }) {
    return Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      category: category,
      priority: priority,
    );
  }

  // copyWith สำหรับ immutable updates
  Task copyWith({
    String? title,
    String? description,
    String? category,
    Priority? priority,
    bool? isCompleted,
    bool? isFavorite,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt,
    );
  }
}

// Extension สำหรับ Priority UI
extension PriorityExtension on Priority {
  String get label {
    switch (this) {
      case Priority.high: return 'สูง';
      case Priority.medium: return 'กลาง';
      case Priority.low: return 'ต่ำ';
    }
  }

  Color get color {
    switch (this) {
      case Priority.high: return Colors.red;
      case Priority.medium: return Colors.orange;
      case Priority.low: return Colors.green;
    }
  }

  IconData get icon {
    switch (this) {
      case Priority.high: return Icons.priority_high;
      case Priority.medium: return Icons.remove;
      case Priority.low: return Icons.arrow_downward;
    }
  }
}


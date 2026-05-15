import 'dart:convert';

class Task {
  final String id;
  String title;
  String priority;
  String status;
  String sprint;
  String owner;
  String assignedBy;
  List<String> labels;
  bool isBlocked;
  String blockReason;
  DateTime createdAt;
  DateTime? dueDate;
  DateTime? shippedAt;

  Task({
    required this.id,
    required this.title,
    required this.priority,
    required this.status,
    required this.sprint,
    required this.owner,
    required this.assignedBy,
    required this.labels,
    required this.isBlocked,
    required this.blockReason,
    required this.createdAt,
    this.dueDate,
    this.shippedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'priority': priority,
      'status': status,
      'sprint': sprint,
      'owner': owner,
      'assignedBy': assignedBy,
      'labels': labels,
      'isBlocked': isBlocked,
      'blockReason': blockReason,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'dueDate': dueDate?.millisecondsSinceEpoch,
      'shippedAt': shippedAt?.millisecondsSinceEpoch,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      priority: map['priority'] ?? 'P2',
      status: map['status'] ?? 'Backlog',
      sprint: map['sprint'] ?? 'This Week',
      owner: map['owner'] ?? '@founder',
      assignedBy: map['assignedBy'] ?? '@founder',
      labels: List<String>.from(map['labels'] ?? []),
      isBlocked: map['isBlocked'] ?? false,
      blockReason: map['blockReason'] ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? DateTime.now().millisecondsSinceEpoch),
      dueDate: map['dueDate'] != null ? DateTime.fromMillisecondsSinceEpoch(map['dueDate']) : null,
      shippedAt: map['shippedAt'] != null ? DateTime.fromMillisecondsSinceEpoch(map['shippedAt']) : null,
    );
  }

  String toJson() => json.encode(toMap());
  factory Task.fromJson(String source) => Task.fromMap(json.decode(source));
}

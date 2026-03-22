class Task {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? startTime;
  final DateTime? endTime;
  final DateTime? notificationTime;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.createdAt,
    this.startTime,
    this.endTime,
    this.notificationTime,
  });

  factory Task.fromGsheets(Map<String, dynamic> json) {
    return Task(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      isCompleted: json['isCompleted'] == 'TRUE',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      startTime: json['startTime'] != null && json['startTime'].toString().isNotEmpty
          ? DateTime.tryParse(json['startTime'])
          : null,
      endTime: json['endTime'] != null && json['endTime'].toString().isNotEmpty
          ? DateTime.tryParse(json['endTime'])
          : null,
      notificationTime: json['notificationTime'] != null && json['notificationTime'].toString().isNotEmpty
          ? DateTime.tryParse(json['notificationTime'])
          : null,
    );
  }

  Map<String, dynamic> toGsheets() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted ? 'TRUE' : 'FALSE',
      'createdAt': createdAt.toIso8601String(),
      'startTime': startTime?.toIso8601String() ?? '',
      'endTime': endTime?.toIso8601String() ?? '',
      'notificationTime': notificationTime?.toIso8601String() ?? '',
    };
  }

  Task copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? startTime,
    DateTime? endTime,
    DateTime? notificationTime,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      notificationTime: notificationTime ?? this.notificationTime,
    );
  }
}



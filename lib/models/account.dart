import 'package:uuid/uuid.dart';

class Account {
  final String id;
  final String name;
  final String type; // 'cash', 'bank', 'ewallet'
  final String icon;
  final DateTime createdAt;

  Account({
    String? id,
    required this.name,
    required this.type,
    this.icon = '💰',
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'icon': icon,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      id: map['id'] as String,
      name: map['name'] as String,
      type: map['type'] as String,
      icon: map['icon'] as String? ?? '💰',
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => toMap();

  factory Account.fromJson(Map<String, dynamic> json) => Account.fromMap(json);

  Account copyWith({
    String? name,
    String? type,
    String? icon,
  }) {
    return Account(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      createdAt: createdAt,
    );
  }
}

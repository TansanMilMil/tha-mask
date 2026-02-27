import 'package:uuid/uuid.dart';

class Credential {
  final String id;
  final String label;
  final String username;
  final String password;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Credential({
    required this.id,
    this.label = '',
    required this.username,
    required this.password,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory Credential.create({
    required String username,
    required String password,
    String label = '',
    String notes = '',
  }) {
    final now = DateTime.now().toUtc();
    return Credential(
      id: const Uuid().v4(),
      label: label,
      username: username,
      password: password,
      notes: notes,
      createdAt: now,
      updatedAt: now,
    );
  }

  Credential copyWith({
    String? label,
    String? username,
    String? password,
    String? notes,
  }) {
    return Credential(
      id: id,
      label: label ?? this.label,
      username: username ?? this.username,
      password: password ?? this.password,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'username': username,
        'password': password,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Credential.fromJson(Map<String, dynamic> json) => Credential(
        id: json['id'] as String,
        label: json['label'] as String? ?? '',
        username: json['username'] as String,
        password: json['password'] as String,
        notes: json['notes'] as String? ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}

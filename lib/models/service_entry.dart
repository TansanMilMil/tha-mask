import 'package:uuid/uuid.dart';
import 'package:tha_mask/models/credential.dart';

class ServiceEntry {
  final String id;
  final String title;
  final String url;
  final String category;
  final List<Credential> credentials;
  final DateTime createdAt;
  final DateTime updatedAt;

  ServiceEntry({
    required this.id,
    required this.title,
    this.url = '',
    this.category = '',
    required this.credentials,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ServiceEntry.create({
    required String title,
    String url = '',
    String category = '',
    List<Credential>? credentials,
  }) {
    final now = DateTime.now().toUtc();
    return ServiceEntry(
      id: const Uuid().v4(),
      title: title,
      url: url,
      category: category,
      credentials: credentials ?? [],
      createdAt: now,
      updatedAt: now,
    );
  }

  ServiceEntry copyWith({
    String? title,
    String? url,
    String? category,
    List<Credential>? credentials,
  }) {
    return ServiceEntry(
      id: id,
      title: title ?? this.title,
      url: url ?? this.url,
      category: category ?? this.category,
      credentials: credentials ?? this.credentials,
      createdAt: createdAt,
      updatedAt: DateTime.now().toUtc(),
    );
  }

  ServiceEntry addCredential(Credential credential) {
    return copyWith(credentials: [...credentials, credential]);
  }

  ServiceEntry updateCredential(Credential updated) {
    return copyWith(
      credentials: credentials.map((c) => c.id == updated.id ? updated : c).toList(),
    );
  }

  ServiceEntry removeCredential(String credentialId) {
    return copyWith(
      credentials: credentials.where((c) => c.id != credentialId).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'url': url,
        'category': category,
        'credentials': credentials.map((c) => c.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ServiceEntry.fromJson(Map<String, dynamic> json) => ServiceEntry(
        id: json['id'] as String,
        title: json['title'] as String,
        url: json['url'] as String? ?? '',
        category: json['category'] as String? ?? '',
        credentials: (json['credentials'] as List<dynamic>)
            .map((e) => Credential.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}

import 'dart:convert';
import 'package:tha_mask/core/constants.dart';
import 'package:tha_mask/models/service_entry.dart';

class Vault {
  final List<ServiceEntry> services;
  final DateTime lastModified;
  final int version;
  final String salt;

  Vault({
    required this.services,
    required this.lastModified,
    required this.version,
    required this.salt,
  });

  factory Vault.empty({required String salt}) {
    return Vault(
      services: [],
      lastModified: DateTime.now().toUtc(),
      version: AppConstants.vaultVersion,
      salt: salt,
    );
  }

  Vault copyWith({
    List<ServiceEntry>? services,
    DateTime? lastModified,
  }) {
    return Vault(
      services: services ?? this.services,
      lastModified: lastModified ?? DateTime.now().toUtc(),
      version: version,
      salt: salt,
    );
  }

  Vault addService(ServiceEntry service) {
    return copyWith(services: [...services, service]);
  }

  Vault updateService(ServiceEntry updated) {
    return copyWith(
      services: services.map((s) => s.id == updated.id ? updated : s).toList(),
    );
  }

  Vault removeService(String serviceId) {
    return copyWith(
      services: services.where((s) => s.id != serviceId).toList(),
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory Vault.fromJsonString(String jsonString) =>
      Vault.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);

  Map<String, dynamic> toJson() => {
        'services': services.map((s) => s.toJson()).toList(),
        'lastModified': lastModified.toIso8601String(),
        'version': version,
        'salt': salt,
      };

  factory Vault.fromJson(Map<String, dynamic> json) => Vault(
        services: (json['services'] as List<dynamic>)
            .map((e) => ServiceEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        lastModified: DateTime.parse(json['lastModified'] as String),
        version: json['version'] as int,
        salt: json['salt'] as String,
      );
}

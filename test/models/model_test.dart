import 'package:flutter_test/flutter_test.dart';
import 'package:tha_mask/models/credential.dart';
import 'package:tha_mask/models/service_entry.dart';
import 'package:tha_mask/models/vault.dart';
import 'package:tha_mask/models/app_settings.dart';

void main() {
  group('Credential', () {
    test('create()でCredentialが生成される', () {
      final cred = Credential.create(
        username: 'user@example.com',
        password: 'secret123',
        label: '個人用',
        notes: 'テストメモ',
      );
      expect(cred.id, isNotEmpty);
      expect(cred.username, 'user@example.com');
      expect(cred.password, 'secret123');
      expect(cred.label, '個人用');
      expect(cred.notes, 'テストメモ');
      expect(cred.createdAt, isNotNull);
    });

    test('toJson/fromJsonのラウンドトリップ', () {
      final original = Credential.create(
        username: 'test',
        password: 'pass',
        label: 'label',
      );
      final json = original.toJson();
      final restored = Credential.fromJson(json);
      expect(restored.id, original.id);
      expect(restored.username, original.username);
      expect(restored.password, original.password);
      expect(restored.label, original.label);
    });

    test('copyWithで更新される', () {
      final original = Credential.create(username: 'old', password: 'old');
      final updated = original.copyWith(username: 'new', password: 'new');
      expect(updated.id, original.id);
      expect(updated.username, 'new');
      expect(updated.password, 'new');
      expect(updated.createdAt, original.createdAt);
    });
  });

  group('ServiceEntry', () {
    test('create()でServiceEntryが生成される', () {
      final service = ServiceEntry.create(
        title: 'Google',
        url: 'https://google.com',
        category: 'メール',
      );
      expect(service.id, isNotEmpty);
      expect(service.title, 'Google');
      expect(service.credentials, isEmpty);
    });

    test('addCredentialでCredentialが追加される', () {
      final service = ServiceEntry.create(title: 'Test');
      final cred = Credential.create(username: 'user', password: 'pass');
      final updated = service.addCredential(cred);
      expect(updated.credentials.length, 1);
      expect(updated.credentials[0].username, 'user');
    });

    test('updateCredentialでCredentialが更新される', () {
      final cred = Credential.create(username: 'old', password: 'pass');
      final service = ServiceEntry.create(title: 'Test', credentials: [cred]);
      final updatedCred = cred.copyWith(username: 'new');
      final updated = service.updateCredential(updatedCred);
      expect(updated.credentials[0].username, 'new');
    });

    test('removeCredentialでCredentialが削除される', () {
      final cred = Credential.create(username: 'user', password: 'pass');
      final service = ServiceEntry.create(title: 'Test', credentials: [cred]);
      final updated = service.removeCredential(cred.id);
      expect(updated.credentials, isEmpty);
    });

    test('toJson/fromJsonのラウンドトリップ', () {
      final cred = Credential.create(username: 'user', password: 'pass');
      final original = ServiceEntry.create(
        title: 'Test',
        url: 'https://test.com',
        category: 'SNS',
        credentials: [cred],
      );
      final json = original.toJson();
      final restored = ServiceEntry.fromJson(json);
      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.credentials.length, 1);
      expect(restored.credentials[0].username, 'user');
    });
  });

  group('Vault', () {
    test('empty()で空のVaultが生成される', () {
      final vault = Vault.empty(salt: 'dGVzdHNhbHQ=');
      expect(vault.services, isEmpty);
      expect(vault.salt, 'dGVzdHNhbHQ=');
      expect(vault.version, 1);
    });

    test('addService/updateService/removeServiceが動作する', () {
      var vault = Vault.empty(salt: 'salt');
      final service = ServiceEntry.create(title: 'Google');
      vault = vault.addService(service);
      expect(vault.services.length, 1);

      final updated = service.copyWith(title: 'Updated');
      vault = vault.updateService(updated);
      expect(vault.services[0].title, 'Updated');

      vault = vault.removeService(service.id);
      expect(vault.services, isEmpty);
    });

    test('toJsonString/fromJsonStringのラウンドトリップ', () {
      final service = ServiceEntry.create(
        title: 'Test',
        credentials: [Credential.create(username: 'u', password: 'p')],
      );
      final original = Vault.empty(salt: 'c2FsdA==').addService(service);
      final json = original.toJsonString();
      final restored = Vault.fromJsonString(json);
      expect(restored.services.length, 1);
      expect(restored.services[0].title, 'Test');
      expect(restored.salt, 'c2FsdA==');
    });
  });

  group('AppSettings', () {
    test('デフォルト値が正しい', () {
      const settings = AppSettings();
      expect(settings.autoLockMinutes, 5);
      expect(settings.clipboardClearSeconds, 30);
    });

    test('toJsonString/fromJsonStringのラウンドトリップ', () {
      const original = AppSettings(autoLockMinutes: 10, clipboardClearSeconds: 60);
      final json = original.toJsonString();
      final restored = AppSettings.fromJsonString(json);
      expect(restored.autoLockMinutes, 10);
      expect(restored.clipboardClearSeconds, 60);
    });
  });

  group('S3Config', () {
    test('isConfiguredが正しく判定される', () {
      expect(S3Config.empty.isConfigured, false);
      const config = S3Config(
        accessKey: 'key',
        secretKey: 'secret',
        bucket: 'bucket',
        region: 'region',
      );
      expect(config.isConfigured, true);
    });

    test('effectiveEndpointが正しく生成される', () {
      const config = S3Config(
        accessKey: 'k',
        secretKey: 's',
        bucket: 'b',
        region: 'ap-northeast-1',
      );
      expect(config.effectiveEndpoint, 's3.ap-northeast-1.amazonaws.com');

      const custom = S3Config(
        accessKey: 'k',
        secretKey: 's',
        bucket: 'b',
        region: 'us-east-1',
        endpoint: 'custom.endpoint.com',
      );
      expect(custom.effectiveEndpoint, 'custom.endpoint.com');
    });
  });
}

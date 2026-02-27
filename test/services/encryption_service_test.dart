import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:tha_mask/services/encryption_service.dart';

void main() {
  late EncryptionService service;

  setUp(() {
    service = EncryptionService();
  });

  group('EncryptionService', () {
    test('generateSaltがBase64文字列を返す', () async {
      final salt = await service.generateSalt();
      expect(salt, isNotEmpty);
      // Base64デコードが成功することを確認
      final bytes = base64Decode(salt);
      expect(bytes.length, 32);
    });

    test('deriveKeyが一貫した鍵を返す', () async {
      final salt = await service.generateSalt();
      final key1 = await service.deriveKey('password', salt);
      final key2 = await service.deriveKey('password', salt);
      final bytes1 = await key1.extractBytes();
      final bytes2 = await key2.extractBytes();
      expect(bytes1, equals(bytes2));
    });

    test('異なるパスワードで異なる鍵が導出される', () async {
      final salt = await service.generateSalt();
      final key1 = await service.deriveKey('password1', salt);
      final key2 = await service.deriveKey('password2', salt);
      final bytes1 = await key1.extractBytes();
      final bytes2 = await key2.extractBytes();
      expect(bytes1, isNot(equals(bytes2)));
    });

    test('hashMasterPasswordが一貫したハッシュを返す', () async {
      final salt = await service.generateSalt();
      final hash1 = await service.hashMasterPassword('password', salt);
      final hash2 = await service.hashMasterPassword('password', salt);
      expect(hash1, hash2);
    });

    test('異なるパスワードで異なるハッシュが返る', () async {
      final salt = await service.generateSalt();
      final hash1 = await service.hashMasterPassword('password1', salt);
      final hash2 = await service.hashMasterPassword('password2', salt);
      expect(hash1, isNot(equals(hash2)));
    });

    test('暗号化→復号のラウンドトリップ', () async {
      final salt = await service.generateSalt();
      final key = await service.deriveKey('master', salt);
      final plaintext = Uint8List.fromList(utf8.encode('Hello, World!'));
      final encrypted = await service.encrypt(plaintext, key);
      expect(encrypted, isNot(equals(plaintext)));
      expect(encrypted.length, greaterThan(plaintext.length));

      final decrypted = await service.decrypt(encrypted, key);
      expect(decrypted, equals(plaintext));
    });

    test('encryptString/decryptStringのラウンドトリップ', () async {
      final salt = await service.generateSalt();
      final key = await service.deriveKey('master', salt);
      const original = 'テスト文字列 with special chars: !@#\$%';
      final encrypted = await service.encryptString(original, key);
      final decrypted = await service.decryptString(encrypted, key);
      expect(decrypted, original);
    });

    test('不正な鍵で復号するとエラーになる', () async {
      final salt = await service.generateSalt();
      final correctKey = await service.deriveKey('correct', salt);
      final wrongKey = await service.deriveKey('wrong', salt);
      final encrypted = await service.encryptString('secret', correctKey);

      expect(
        () => service.decryptString(encrypted, wrongKey),
        throwsA(anything),
      );
    });

    test('毎回異なるnonceが使用される（暗号文が異なる）', () async {
      final salt = await service.generateSalt();
      final key = await service.deriveKey('master', salt);
      const plaintext = 'same data';
      final encrypted1 = await service.encryptString(plaintext, key);
      final encrypted2 = await service.encryptString(plaintext, key);
      // nonceが異なるため暗号文も異なる
      expect(encrypted1, isNot(equals(encrypted2)));
    });

    test('大きなデータでも暗号化/復号できる', () async {
      final salt = await service.generateSalt();
      final key = await service.deriveKey('master', salt);
      // 100KBのデータ
      final largeData = List.generate(100000, (i) => i % 256);
      final plaintext = Uint8List.fromList(largeData);
      final encrypted = await service.encrypt(plaintext, key);
      final decrypted = await service.decrypt(encrypted, key);
      expect(decrypted, equals(plaintext));
    });
  });
}

import 'dart:convert';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';
import 'package:tha_mask/core/constants.dart';

class EncryptionService {
  final AesGcm _aesGcm = AesGcm.with256bits();

  /// ランダムなsaltを生成し、Base64文字列で返す
  Future<String> generateSalt() async {
    final salt = List<int>.generate(
      AppConstants.saltLength,
      (_) => SecretKeyData.random(length: 1).bytes[0],
    );
    return base64Encode(Uint8List.fromList(salt));
  }

  /// マスターパスワードとsaltからAES-256鍵を導出する
  Future<SecretKey> deriveKey(String masterPassword, String saltBase64) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: AppConstants.pbkdf2Iterations,
      bits: AppConstants.keyLength * 8,
    );
    final salt = base64Decode(saltBase64);
    final secretKey = await pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(masterPassword)),
      nonce: salt,
    );
    return secretKey;
  }

  /// マスターパスワードのハッシュを生成する（ログイン検証用）
  Future<String> hashMasterPassword(String masterPassword, String saltBase64) async {
    final sha256 = Sha256();
    final salt = base64Decode(saltBase64);
    final data = utf8.encode(masterPassword) + salt;
    final hash = await sha256.hash(data);
    return base64Encode(hash.bytes);
  }

  /// データをAES-256-GCMで暗号化する
  /// 戻り値: [12バイトnonce][ciphertext][16バイトMAC]
  Future<Uint8List> encrypt(Uint8List plaintext, SecretKey key) async {
    final secretBox = await _aesGcm.encrypt(
      plaintext,
      secretKey: key,
    );
    // nonce + ciphertext + mac を連結
    final result = BytesBuilder();
    result.add(secretBox.nonce);
    result.add(secretBox.cipherText);
    result.add(secretBox.mac.bytes);
    return result.toBytes();
  }

  /// AES-256-GCMで復号する
  Future<Uint8List> decrypt(Uint8List encryptedData, SecretKey key) async {
    if (encryptedData.length < AppConstants.nonceLength + 16) {
      throw const FormatException('暗号化データが短すぎます');
    }
    final nonce = encryptedData.sublist(0, AppConstants.nonceLength);
    final macStart = encryptedData.length - 16;
    final cipherText = encryptedData.sublist(AppConstants.nonceLength, macStart);
    final mac = Mac(encryptedData.sublist(macStart));

    final secretBox = SecretBox(
      cipherText,
      nonce: nonce,
      mac: mac,
    );

    final plaintext = await _aesGcm.decrypt(
      secretBox,
      secretKey: key,
    );
    return Uint8List.fromList(plaintext);
  }

  /// 文字列を暗号化する
  Future<Uint8List> encryptString(String plaintext, SecretKey key) async {
    return encrypt(Uint8List.fromList(utf8.encode(plaintext)), key);
  }

  /// 暗号化データを文字列に復号する
  Future<String> decryptString(Uint8List encryptedData, SecretKey key) async {
    final plaintext = await decrypt(encryptedData, key);
    return utf8.decode(plaintext);
  }
}

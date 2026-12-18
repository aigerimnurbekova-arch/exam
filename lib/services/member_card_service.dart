import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the member card number encrypted:
/// Keychain on iOS, KeyStore on Android.
class MemberCardService {
  const MemberCardService();

  static const String _key = 'member_card';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  Future<String?> read() => _storage.read(key: _key);

  Future<void> save(String number) => _storage.write(key: _key, value: number);

  Future<void> delete() => _storage.delete(key: _key);
}

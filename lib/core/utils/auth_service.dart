import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class AuthService {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static final LocalAuthentication _localAuth = LocalAuthentication();
  
  static const String _masterPasswordKey = 'master_password';
  static const String _biometricEnabledKey = 'biometric_enabled';

  /// Cihazda ana şifrenin kayıtlı olup olmadığını kontrol eder.
  static Future<bool> isMasterPasswordSet() async {
    try {
      final password = await _secureStorage.read(key: _masterPasswordKey);
      return password != null && password.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Yeni bir ana şifre belirler.
  static Future<void> setMasterPassword(String password) async {
    await _secureStorage.write(key: _masterPasswordKey, value: password);
  }

  /// Girilen şifrenin doğruluğunu kontrol eder.
  static Future<bool> verifyMasterPassword(String inputPassword) async {
    try {
      final savedPassword = await _secureStorage.read(key: _masterPasswordKey);
      return savedPassword == inputPassword;
    } catch (e) {
      return false;
    }
  }

  /// Ana şifreyi siler
  static Future<void> clearMasterPassword() async {
    await _secureStorage.delete(key: _masterPasswordKey);
  }

  /// Biyometrik giriş açık mı kontrol eder
  static Future<bool> isBiometricEnabled() async {
    final value = await _secureStorage.read(key: _biometricEnabledKey);
    return value == 'true';
  }

  /// Biyometrik girişi aç/kapat
  static Future<void> setBiometricEnabled(bool enabled) async {
    await _secureStorage.write(key: _biometricEnabledKey, value: enabled.toString());
  }

  /// Cihazda biyometri kullanılabilir mi kontrol eder
  static Future<bool> canUseBiometrics() async {
    try {
      return await _localAuth.canCheckBiometrics || await _localAuth.isDeviceSupported();
    } catch (e) {
      return false;
    }
  }

  /// Biyometrik doğrulama yapar
  static Future<bool> authenticateWithBiometrics() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'Şifrelerinize erişmek için doğrulama yapın',
      );
    } catch (e) {
      return false;
    }
  }
}

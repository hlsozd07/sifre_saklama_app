import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/passwords/data/models/password_model.dart'; // Import to register adapters

class DatabaseService {
  static const String _passwordsBoxName = 'passwords_box';
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  
  // Singleton Pattern
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Future<void> init() async {
    await Hive.initFlutter();

    // 1. Check if encryption key exists in Secure Storage
    const keyString = 'hive_encryption_key';
    String? encryptionKeyStr;
    
    try {
      encryptionKeyStr = await _secureStorage.read(key: keyString);
    } catch (e) {
      // Emülatörlerde/cihazlarda önbellek bozulmaları sonucunda okuma hatalarına karşı
      await _secureStorage.deleteAll();
      encryptionKeyStr = null;
    }
    
    // 2. If it does not exist, generate one and save it securely
    if (encryptionKeyStr == null) {
      final key = Hive.generateSecureKey();
      encryptionKeyStr = base64UrlEncode(key);
      try {
        await _secureStorage.write(key: keyString, value: encryptionKeyStr);
      } catch (e) {
        // Yazma hatası oluşursa (çok nadir, ama secure storage arızasında olabilir)
      }
    }

    // 3. Decode the key
    final encryptionKey = base64Url.decode(encryptionKeyStr);

    // 4. Register Type Adapters
    try {
      Hive.registerAdapter(AccountInfoAdapter());
      Hive.registerAdapter(PlatformItemAdapter());
      Hive.registerAdapter(CategoryAdapter());
    } catch (e) {
      // Hot restart sonrası zaten register edildiyse oluşan hatayı yoksay
    }

    // 5. Open the encrypted Box
    try {
      await Hive.openBox<Category>(
        _passwordsBoxName,
        encryptionCipher: HiveAesCipher(encryptionKey),
      );
    } catch (e) {
      // Anahtar değişmesi veya bozuk veri dosyası gibi sebeplerle kutu açılamıyorsa 
      // eski bozuk kutuyu silip temiz bir tane açıyoruz
      await Hive.deleteBoxFromDisk(_passwordsBoxName);
      await Hive.openBox<Category>(
        _passwordsBoxName,
        encryptionCipher: HiveAesCipher(encryptionKey),
      );
    }
  }

  // Helper method to get the box easily
  static Box<Category> getPasswordsBox() {
    return Hive.box<Category>(_passwordsBoxName);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/tech_background.dart';
import '../../../../core/theme/glassmorphic_card.dart';
import '../../../../core/theme/neon_text_field.dart';
import '../../../../core/theme/neon_button.dart';
import '../../../../core/utils/auth_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _storage = const FlutterSecureStorage();
  
  bool _biometricEnabled = false;
  int _autoLockMinutes = 1;
  
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isChangingPassword = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final bioEnabled = await AuthService.isBiometricEnabled();
    final lockStr = await _storage.read(key: 'autolock_minutes');
    
    if (mounted) {
      setState(() {
        _biometricEnabled = bioEnabled;
        _autoLockMinutes = int.tryParse(lockStr ?? '1') ?? 1;
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  Future<void> _changePassword() async {
    final currentPass = _currentPasswordController.text.trim();
    final newPass = _newPasswordController.text.trim();
    final confirmPass = _confirmPasswordController.text.trim();

    if (currentPass.isEmpty || newPass.isEmpty || confirmPass.isEmpty) {
      _showError('Tüm alanları doldurun.');
      return;
    }

    if (newPass != confirmPass) {
      _showError('Yeni şifreler eşleşmiyor.');
      return;
    }

    if (newPass.length < 6) {
      _showError('Yeni şifre en az 6 karakter olmalı.');
      return;
    }

    setState(() => _isChangingPassword = true);

    final isValid = await AuthService.verifyMasterPassword(currentPass);
    if (!isValid) {
      _showError('Mevcut şifre hatalı.');
      setState(() => _isChangingPassword = false);
      return;
    }

    await AuthService.setMasterPassword(newPass);
    _currentPasswordController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();
    _showSuccess('Ana şifreniz başarıyla değiştirildi.');
    
    setState(() => _isChangingPassword = false);
  }

  Future<void> _toggleBiometric(bool value) async {
    final canUse = await AuthService.canUseBiometrics();
    if (!canUse && value) {
      _showError('Cihazınızda biyometrik özellik bulunmuyor veya ayarlanmamış.');
      return;
    }

    await AuthService.setBiometricEnabled(value);
    setState(() {
      _biometricEnabled = value;
    });
  }

  Future<void> _changeAutoLock(int? value) async {
    if (value != null) {
      await _storage.write(key: 'autolock_minutes', value: value.toString());
      setState(() {
        _autoLockMinutes = value;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Ayarlar'),
        centerTitle: true,
      ),
      extendBodyBehindAppBar: true,
      body: TechBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('GÜVENLİK AYARLARI', style: AppTheme.labelLarge.copyWith(color: AppTheme.primaryAccent)),
                const SizedBox(height: 16),
                
                GlassmorphicCard(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Biyometrik Giriş (TouchID/FaceID)', style: TextStyle(color: Colors.white)),
                        activeTrackColor: AppTheme.primaryAccent.withValues(alpha: 0.5),
                        activeThumbColor: AppTheme.primaryAccent,
                        value: _biometricEnabled,
                        onChanged: _toggleBiometric,
                      ),
                      const Divider(color: AppTheme.glassBorderColor),
                      ListTile(
                        title: const Text('Otomatik Kilitleme Süresi', style: TextStyle(color: Colors.white)),
                        trailing: DropdownButton<int>(
                          dropdownColor: AppTheme.backgroundEnd,
                          value: _autoLockMinutes,
                          style: const TextStyle(color: AppTheme.primaryAccent),
                          underline: const SizedBox(),
                          items: const [
                            DropdownMenuItem(value: 0, child: Text('Hemen')),
                            DropdownMenuItem(value: 1, child: Text('1 Dakika')),
                            DropdownMenuItem(value: 5, child: Text('5 Dakika')),
                            DropdownMenuItem(value: 15, child: Text('15 Dakika')),
                          ],
                          onChanged: _changeAutoLock,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),
                Text('ANA ŞİFREYİ DEĞİŞTİR', style: AppTheme.labelLarge.copyWith(color: AppTheme.primaryAccent)),
                const SizedBox(height: 16),
                
                GlassmorphicCard(
                  child: Column(
                    children: [
                      NeonTextField(
                        controller: _currentPasswordController,
                        labelText: 'Mevcut Şifre',
                        hintText: 'Şu anki ana şifreniz',
                        isPassword: true,
                      ),
                      const SizedBox(height: 16),
                      NeonTextField(
                        controller: _newPasswordController,
                        labelText: 'Yeni Şifre',
                        hintText: 'En az 6 karakter',
                        isPassword: true,
                      ),
                      const SizedBox(height: 16),
                      NeonTextField(
                        controller: _confirmPasswordController,
                        labelText: 'Yeni Şifreyi Doğrula',
                        hintText: 'Yeni şifreyi tekrar girin',
                        isPassword: true,
                      ),
                      const SizedBox(height: 24),
                      NeonButton(
                        text: 'ŞİFREYİ GÜNCELLE',
                        isLoading: _isChangingPassword,
                        onPressed: _changePassword,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}

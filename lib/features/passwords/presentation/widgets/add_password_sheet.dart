import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/neon_text_field.dart';
import '../../../../core/theme/neon_button.dart';
import '../../../../core/utils/password_generator.dart';
import '../../data/models/password_model.dart';
import '../providers/home_provider.dart';

class AddPasswordSheet extends StatefulWidget {
  const AddPasswordSheet({super.key});

  @override
  State<AddPasswordSheet> createState() => _AddPasswordSheetState();
}

class _AddPasswordSheetState extends State<AddPasswordSheet> {
  final _categoryController = TextEditingController();
  final _platformController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _categoryController.dispose();
    _platformController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _generatePassword() {
    final newPass = PasswordGenerator.generate(16);
    setState(() {
      _passwordController.text = newPass;
    });
  }

  void _savePassword() {
    final categoryName = _categoryController.text.trim().toUpperCase();
    final platformName = _platformController.text.trim().toUpperCase();
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (categoryName.isEmpty || platformName.isEmpty || username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen tüm alanları doldurun!')),
      );
      return;
    }

    final provider = Provider.of<HomeProvider>(context, listen: false);

    Category? targetCategory;
    try {
      targetCategory = provider.categories.firstWhere((cat) => cat.name == categoryName);
    } catch (e) {
      targetCategory = Category(name: categoryName, platforms: []);
    }

    PlatformItem? targetPlatform;
    try {
      targetPlatform = targetCategory.platforms.firstWhere((plat) => plat.title == platformName);
    } catch (e) {
      targetPlatform = PlatformItem(title: platformName, accounts: []);
      targetCategory.platforms.add(targetPlatform);
    }

    targetPlatform.accounts.add(AccountInfo(username: username, password: password));

    provider.addOrUpdateCategory(targetCategory);
    
    final newIndex = provider.categories.indexOf(targetCategory);
    if (newIndex != -1) {
      provider.selectCategory(newIndex);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border.all(color: AppTheme.primaryAccent.withValues(alpha: 0.5), width: 2),
          boxShadow: const [
            BoxShadow(color: Color(0x3300E5FF), blurRadius: 20, spreadRadius: 2)
          ]
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'YENİ ŞİFRE EKLE',
                textAlign: TextAlign.center,
                style: AppTheme.displayLarge.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 24),
              NeonTextField(
                controller: _categoryController,
                labelText: 'Kategori (Örn: Sosyal Medya)',
                hintText: 'Kategori adı girin',
              ),
              const SizedBox(height: 16),
              NeonTextField(
                controller: _platformController,
                labelText: 'Platform (Örn: Instagram)',
                hintText: 'Platform adı girin',
              ),
              const SizedBox(height: 16),
              NeonTextField(
                controller: _usernameController,
                labelText: 'Kullanıcı Adı',
                hintText: 'Kullanıcı adınızı girin',
              ),
              const SizedBox(height: 16),
              Stack(
                alignment: Alignment.centerRight,
                children: [
                  NeonTextField(
                    controller: _passwordController,
                    labelText: 'Şifre',
                    hintText: 'Şifrenizi girin',
                    isPassword: true,
                  ),
                  Positioned(
                    right: 48, // offset inside text field
                    child: IconButton(
                      icon: const Icon(Icons.casino, color: AppTheme.primaryAccent),
                      tooltip: 'Rastgele Şifre Üret',
                      onPressed: _generatePassword,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              NeonButton(
                text: 'KAYDET',
                onPressed: _savePassword,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

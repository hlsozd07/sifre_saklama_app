import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/neon_text_field.dart';
import '../../../../core/theme/neon_button.dart';
import '../../../../core/theme/tech_background.dart';
import '../../../../core/utils/auth_service.dart';
import '../../../../core/animations/page_transitions.dart';
import '../../../passwords/presentation/pages/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  bool _isFirstRun = false;
  bool _isCheckingStatus = true;

  @override
  void initState() {
    super.initState();
    _checkFirstRun();
  }

  Future<void> _checkFirstRun() async {
    final isSet = await AuthService.isMasterPasswordSet();
    
    if (isSet) {
      final isBioEnabled = await AuthService.isBiometricEnabled();
      if (isBioEnabled) {
        final canUse = await AuthService.canUseBiometrics();
        if (canUse) {
          final authenticated = await AuthService.authenticateWithBiometrics();
          if (authenticated) {
            _goToHome();
            return;
          }
        }
      }
    }

    if (mounted) {
      setState(() {
        _isFirstRun = !isSet;
        _isCheckingStatus = false;
      });
    }
  }

  Future<void> _authenticateBiometric() async {
    final canUse = await AuthService.canUseBiometrics();
    if (!canUse) {
      _showError('Cihazınızda biyometrik doğrulama bulunmuyor veya kapalı.');
      return;
    }
    final authenticated = await AuthService.authenticateWithBiometrics();
    if (authenticated) {
      _goToHome();
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() async {
    final password = _passwordController.text.trim();
    if (password.isEmpty) {
      _showError('Lütfen şifrenizi girin.');
      return;
    }

    setState(() => _isLoading = true);

    if (_isFirstRun) {
      final confirmPassword = _confirmPasswordController.text.trim();
      if (password != confirmPassword) {
        _showError('Şifreler eşleşmiyor.');
        setState(() => _isLoading = false);
        return;
      }
      
      // Şifre kuralları eklenebilir (min 6 karakter vs.)
      if (password.length < 6) {
        _showError('Şifre en az 6 karakter olmalıdır.');
        setState(() => _isLoading = false);
        return;
      }

      await AuthService.setMasterPassword(password);
      _goToHome();
    } else {
      final isValid = await AuthService.verifyMasterPassword(password);
      if (isValid) {
        _goToHome();
      } else {
        _showError('Hatalı şifre. Lütfen tekrar deneyin.');
        setState(() => _isLoading = false);
      }
    }
  }

  void _goToHome() {
    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageTransitions.fadeScaleRoute(const HomeScreen()),
      );
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: _isCheckingStatus
            ? const Center(
                key: ValueKey('loading'),
                child: CircularProgressIndicator(color: AppTheme.primaryAccent),
              )
            : TechBackground(
                key: const ValueKey('content'),
                child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Logo/Title area
              Text(
                'PASSWORD',
                textAlign: TextAlign.center,
                style: AppTheme.displayLarge.copyWith(letterSpacing: 2),
              ),
              Text(
                'BASE',
                textAlign: TextAlign.center,
                style: AppTheme.displayLarge.copyWith(letterSpacing: 2, height: 1.0),
              ),
              const SizedBox(height: 48),

              Center(
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundColor,
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: AppTheme.glassBorderColor,
                      width: 2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x3300E5FF),
                        blurRadius: 30,
                        spreadRadius: 5,
                      )
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.primaryAccent,
                          width: 2,
                        ),
                      ),
                      child: GestureDetector(
                        onTap: _isFirstRun ? null : _authenticateBiometric,
                        child: Icon(
                          Icons.fingerprint_rounded,
                          size: 64,
                          color: _isFirstRun 
                              ? AppTheme.primaryAccent.withValues(alpha: 0.3) 
                              : AppTheme.primaryAccent,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 64),

              Text(
                _isFirstRun ? 'LÜTFEN BİR ANA ŞİFRE BELİRLEYİN' : 'ANA ŞİFRENİZİ GİRİN',
                textAlign: TextAlign.center,
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.primaryAccent),
              ),
              const SizedBox(height: 24),

              NeonTextField(
                controller: _passwordController,
                labelText: _isFirstRun ? 'YENİ ANA ŞİFRE' : 'ŞİFRE',
                hintText: _isFirstRun ? 'En az 6 karakter' : 'Şifreniz',
                isPassword: true,
              ),
              
              if (_isFirstRun) ...[
                const SizedBox(height: 24),
                NeonTextField(
                  controller: _confirmPasswordController,
                  labelText: 'ŞİFREYİ DOĞRULA',
                  hintText: 'Şifrenizi tekrar girin',
                  isPassword: true,
                ),
              ],

              const SizedBox(height: 48),

              NeonButton(
                text: _isFirstRun ? 'KAYDET VE GİRİŞ YAP' : 'GİRİŞ YAPIN',
                isLoading: _isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

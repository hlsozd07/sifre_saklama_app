import 'package:flutter/material.dart';
import '../../features/auth/presentation/pages/login_screen.dart';
import '../../main.dart'; // To access navigatorKey
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LifecycleManager extends StatefulWidget {
  final Widget child;
  
  const LifecycleManager({super.key, required this.child});

  @override
  State<LifecycleManager> createState() => _LifecycleManagerState();
}

class _LifecycleManagerState extends State<LifecycleManager> with WidgetsBindingObserver {
  DateTime? _pausedTime;
  final _storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<int> _getAutoLockMinutes() async {
    final value = await _storage.read(key: 'autolock_minutes');
    return int.tryParse(value ?? '1') ?? 1; // Default 1 minute
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.paused) {
      _pausedTime = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      if (_pausedTime != null) {
        final difference = DateTime.now().difference(_pausedTime!);
        final autoLockMinutes = await _getAutoLockMinutes();
        
        // If autolock is 0, it means 'Immediately'
        if (difference.inMinutes >= autoLockMinutes || autoLockMinutes == 0) {
          navigatorKey.currentState?.pushAndRemoveUntil(
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) => const LoginScreen(),
              transitionDuration: Duration.zero,
            ),
            (route) => false,
          );
        }
      }
      _pausedTime = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

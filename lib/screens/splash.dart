import 'package:flutter/material.dart';
import '../core/i18n.dart';
import '../core/store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'onboarding.dart';
import 'shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashState();
}

class _SplashState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..forward();
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2100), () {
      if (!mounted) return;
      final s = StoreScope.read(context);
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => s.settings.onboarded ? const Shell() : const Onboarding(),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ));
    });
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.forest, Color(0xFF1C6B3B)])),
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) {
              final t = Curves.easeOutBack.transform(_c.value.clamp(0, 1));
              return Opacity(
                opacity: _c.value.clamp(0, 1),
                child: Transform.scale(
                  scale: 0.6 + 0.4 * t,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const AppLogo(size: 120),
                    const SizedBox(height: 22),
                    const Text('AGRIVISION', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: 4)),
                    const SizedBox(height: 6),
                    Text(context.tr('ذكاء زراعي لمحصول أصح', 'Smart farming, healthier crops'), style: const TextStyle(color: Color(0xFFCDE8B8))),
                    const SizedBox(height: 32),
                    const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.lime)),
                  ]),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

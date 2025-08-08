import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'onboarding_screen.dart'; // 로그인 안 된 경우 보여줄 온보딩 화면
import 'home_explore_entry_screen.dart'; // 로그인된 경우 이동할 홈 화면

// ✅ SplashScreen StatefulWidget
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateAfterDelay(); // 앱 실행 시 2초 대기 후 로그인 상태 확인
  }

  // ✅ 2초 후 로그인 상태 확인 및 분기
  void _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 2));

    final user = FirebaseAuth.instance.currentUser;

    if (!mounted) return; // 안전한 상태 확인

    if (user != null) {
      // ✅ 로그인된 상태 → 홈 화면으로 이동
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeExploreEntryScreen()),
      );
    } else {
      // ❌ 로그인 안 된 상태 → 온보딩 화면으로 이동
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ✅ 로고만 가운데 표시
      body: Center(
        child: Image.asset(
          'assets/images/logo.png',
          width: 220,
          height: 220,
        ),
      ),
    );
  }
}

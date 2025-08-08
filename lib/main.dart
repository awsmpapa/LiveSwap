import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'screens/splash_screen.dart'; // ✅ 앱 시작 시 표시할 Splash 화면
import 'screens/sign_up_screen.dart';
import 'screens/login_screen.dart';
import 'screens/auth_gate.dart';
import 'screens/profile_screen.dart';
import 'screens/live_camera_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/map_explore_screen.dart';
import 'screens/home_explore_entry_screen.dart'; // ✅ 로그인 이후 진입할 홈 화면

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyBQkRpd7A2ODuOomN9vFHfl3VM-p9Jx_iA",
      authDomain: "liveswap-c9851.firebaseapp.com",
      projectId: "liveswap-c9851",
      storageBucket: "liveswap-c9851.appspot.com",
      messagingSenderId: "485521781012",
      appId: "1:485521781012:web:f288ce6f6a4ea59d215201",
      measurementId: "G-CN8NKX63V4",
    ),
  );
  runApp(const LiveSwapApp());
}

class LiveSwapApp extends StatelessWidget {
  const LiveSwapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LiveSwap',
      debugShowCheckedModeBanner: false,

      // ✅ 앱 시작 시 SplashScreen부터 보여줌 (2초 후 Onboarding으로 자동 이동)
      home: const SplashScreen(),

      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(), // ✅ 회원가입 경로 추가
        '/profile': (context) => const ProfileScreen(),
        '/camera': (context) => const LiveCameraScreen(),
        '/explore': (context) => const ExploreScreen(),
        '/mapSelect': (context) => const MapExploreScreen(),
        '/home': (context) => const HomeExploreEntryScreen(), // ✅ 홈 화면 경로 명시
        '/auth': (context) => const AuthGate(),
        '/splash': (context) => const SplashScreen(),
      },
    );
  }
}

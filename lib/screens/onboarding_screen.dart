import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'sign_up_screen.dart'; // ⬅️ 회원가입 화면도 연결되게 추가

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<Map<String, String>> onboardingData = [
    {
      "title": "모두의 지금을 담다.",
      "subtitle": "30초. 그 순간이 곧 너야."
    },
    {
      "title": "지금, 너의 30초를 보여줘.",
      "subtitle": "꾸미지 않은 지금, 전 세계의 30초가 연결됩니다."
    },
    {
      "title": "우리의 지금이 만나는 곳.",
      "subtitle": "나의 30초, 너의 30초, 그리고 세상의 지금이 연결됩니다."
    },
  ];

  void _nextPage() {
    if (_currentIndex < onboardingData.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView.builder(
        controller: _pageController,
        itemCount: onboardingData.length,
        onPageChanged: (index) {
          setState(() => _currentIndex = index);
        },
        itemBuilder: (context, index) {
          final item = onboardingData[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 48.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ✅ 1. 로고 이미지 추가
                Image.asset(
                  'assets/images/logo.png',
                  width: 100,
                  height: 100,
                ),
                const SizedBox(height: 40),

                // ✅ 2. 기존 텍스트 영역
                Text(
                  item['title']!,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Text(
                  item['subtitle']!,
                  style: const TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                // ✅ 3. 다음 / 시작하기 버튼
                ElevatedButton(
                  onPressed: _nextPage,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  ),
                  child: Text(
                    _currentIndex == onboardingData.length - 1 ? '로그인하기' : '다음',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),

                // ✅ 4. 마지막 페이지일 때만 회원가입 버튼 추가
                if (_currentIndex == onboardingData.length - 1)
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SignUpScreen()),
                      );
                    },
                    child: const Text('아직 계정이 없으신가요? 회원가입'),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

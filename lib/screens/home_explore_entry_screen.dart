import 'package:flutter/material.dart';

class HomeExploreEntryScreen extends StatelessWidget {
  const HomeExploreEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("LiveSwap 🌀")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "지금 누구의 세상을 볼까요?",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),

            // 🌍 전 세계 랜덤 영상 보기
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/explore');
              },
              icon: const Icon(Icons.public),
              label: const Text("🌍 전 세계 랜덤 영상 보기"),
            ),
            const SizedBox(height: 20),

            // 📍 특정 도시 영상 보기 → 지도 선택
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/mapSelect');
              },
              icon: const Icon(Icons.map),
              label: const Text("📍 특정 도시 영상 보기 (지도에서 선택)"),
            ),
            const SizedBox(height: 40),

            const Text(
              "“지금 이 순간만 존재합니다. 지나간 영상은 다시 볼 수 없어요.”",
              style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}

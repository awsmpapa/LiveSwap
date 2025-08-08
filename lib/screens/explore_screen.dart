import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:video_player/video_player.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final PageController _pageController = PageController();
  List<DocumentSnapshot> _videos = [];
  int _currentIndex = 0;
  VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadVideos() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('liveVideos')
        .orderBy('uploadedAt', descending: true)
        .limit(20)
        .get();

    setState(() {
      _videos = snapshot.docs;
    });

    if (_videos.isNotEmpty) {
      _initializeVideo(_videos[0]['videoUrl']);
    }
  }

  Future<void> _initializeVideo(String url) async {
    _videoController?.dispose();
    _videoController = VideoPlayerController.network(url);
    await _videoController!.initialize();
    _videoController!.play();
    _videoController!.setLooping(false);
    _videoController!.addListener(() {
      if (_videoController!.value.position >= _videoController!.value.duration) {
        _goToNextVideo(); // 자동 넘김
      }
    });

    setState(() {});
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
    final url = _videos[index]['videoUrl'];
    _initializeVideo(url);
  }

  void _goToNextVideo() {
    if (_currentIndex < _videos.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else {
      // 마지막 영상 → 처음으로 루프
      _pageController.jumpToPage(0);
      _initializeVideo(_videos[0]['videoUrl']);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_videos.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('지금 이 순간, 탐험하기')),
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: _videos.length,
        onPageChanged: _onPageChanged,
        itemBuilder: (context, index) {
          final video = _videos[index];
          final city = video['city'] ?? '';
          final country = video['country'] ?? '';
          final timestamp = (video['uploadedAt'] as Timestamp).toDate();

          return Stack(
            children: [
              if (_currentIndex == index && _videoController?.value.isInitialized == true)
                SizedBox.expand(
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _videoController!.value.size.width,
                      height: _videoController!.value.size.height,
                      child: VideoPlayer(_videoController!),
                    ),
                  ),
                ),
              Positioned(
                bottom: 60,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$city, $country',
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '업로드: ${timestamp.toLocal()}',
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

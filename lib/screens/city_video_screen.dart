import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:video_player/video_player.dart';

class CityVideoScreen extends StatefulWidget {
  final String cityName;

  const CityVideoScreen({super.key, required this.cityName});

  @override
  State<CityVideoScreen> createState() => _CityVideoScreenState();
}

class _CityVideoScreenState extends State<CityVideoScreen> {
  List<DocumentSnapshot> _videos = [];
  int _currentIndex = 0;
  VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    _loadCityVideos();
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _loadCityVideos() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('liveVideos')
        .where('city', isEqualTo: widget.cityName)
        .where(
          'uploadedAt',
          isGreaterThan: Timestamp.fromDate(
            DateTime.now().subtract(const Duration(minutes: 30)),
          ),
        )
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
    setState(() {});
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
    final url = _videos[index]['videoUrl'];
    _initializeVideo(url);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.cityName}의 지금')),
      body: _videos.isEmpty
          ? const Center(child: Text('지금 이 순간, 이 도시는 잠잠해요.'))
          : PageView.builder(
              scrollDirection: Axis.vertical,
              itemCount: _videos.length,
              onPageChanged: _onPageChanged,
              itemBuilder: (context, index) {
                final video = _videos[index];
                final url = video['videoUrl'];
                final emotion = video['emotion'] ?? '';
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
                          if (emotion.isNotEmpty)
                            Text(
                              emotion,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 18),
                            ),
                            
                          const SizedBox(height: 8),
                          Text(
                            '${widget.cityName}, $country',
                            style: const TextStyle(color: Colors.white, fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '업로드: ${timestamp.toLocal()}',
                            style: const TextStyle(color: Colors.white70, fontSize: 13),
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

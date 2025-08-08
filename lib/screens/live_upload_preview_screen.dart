import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

// ✅ 새로 추가된 패키지
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

class LiveUploadPreviewScreen extends StatefulWidget {
  final String videoPath;

  const LiveUploadPreviewScreen({super.key, required this.videoPath});

  @override
  State<LiveUploadPreviewScreen> createState() => _LiveUploadPreviewScreenState();
}

class _LiveUploadPreviewScreenState extends State<LiveUploadPreviewScreen> {
  late VideoPlayerController _controller;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(File(widget.videoPath))
      ..initialize().then((_) {
        setState(() {});
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _uploadVideo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isUploading = true);

    try {
      final file = File(widget.videoPath);
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.mp4';

      final ref = FirebaseStorage.instance.ref().child('videos/${user.uid}/$fileName');
      await ref.putFile(file);
      final url = await ref.getDownloadURL();

      // ✅ 위치 정보 가져오기
      final position = await Geolocator.getCurrentPosition();
      final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      final city = placemarks.first.locality ?? 'Unknown';
      final country = placemarks.first.country ?? 'Unknown';

      // ✅ 썸네일 생성 및 업로드
      final thumbnailData = await VideoThumbnail.thumbnailData(
        video: widget.videoPath,
        imageFormat: ImageFormat.JPEG,
        maxHeight: 480,
        quality: 75,
      );

      final thumbRef = FirebaseStorage.instance.ref().child('thumbnails/${user.uid}/$fileName.jpg');
      await thumbRef.putData(thumbnailData!);
      final thumbnailUrl = await thumbRef.getDownloadURL();

      // ✅ Firestore에 저장
      await FirebaseFirestore.instance.collection('liveVideos').add({
        'videoUrl': url,
        'uploadedAt': Timestamp.now(),
        'latitude': position.latitude,
        'longitude': position.longitude,
        'city': city,
        'country': country,
        'thumbnailUrl': thumbnailUrl,
        'uid': user.uid,
        // 필요한 경우 emotion/category 필드도 이곳에 추가 가능
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ 업로드 완료")),
      );

      debugPrint("🔥 업로드된 URL: $url");
      Navigator.popUntil(context, (route) => route.isFirst); // 홈으로 복귀

    } catch (e) {
      debugPrint("❌ 업로드 실패: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ 업로드 실패")),
      );
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("영상 미리보기"),
        backgroundColor: Colors.deepPurple,
      ),
      body: _controller.value.isInitialized
          ? Column(
              children: [
                AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: VideoPlayer(_controller),
                ),
                const SizedBox(height: 20),
                if (_isUploading)
                  const CircularProgressIndicator()
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _uploadVideo,
                        icon: const Icon(Icons.upload),
                        label: const Text("이 영상 업로드"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context); // 다시 촬영하러 돌아감
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text("다시 촬영"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        ),
                      ),
                    ],
                  ),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}

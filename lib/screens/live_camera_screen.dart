import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'live_upload_preview_screen.dart'; // 다음 단계에서 만들 파일

class LiveCameraScreen extends StatefulWidget {
  const LiveCameraScreen({super.key});

  @override
  State<LiveCameraScreen> createState() => _LiveCameraScreenState();
}

class _LiveCameraScreenState extends State<LiveCameraScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _recordVideo() async {
    final XFile? video = await _picker.pickVideo(source: ImageSource.camera, maxDuration: const Duration(seconds: 30));

    if (video != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LiveUploadPreviewScreen(videoPath: video.path),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("촬영이 취소되었습니다.")),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _recordVideo(); // 진입하자마자 촬영 시작
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: CircularProgressIndicator(color: Colors.deepPurple),
      ),
    );
  }
}

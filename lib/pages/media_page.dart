import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

class MediaPage extends StatefulWidget {
  const MediaPage({super.key});

  @override
  State<MediaPage> createState() => _MediaPageState();
}

class _MediaPageState extends State<MediaPage> {
  File? _imageFile;
  VideoPlayerController? _videoController;
  final ImagePicker _picker = ImagePicker();

  // 📁 Pilih gambar dari galeri
  Future<void> _pickFromGallery() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

  // 📷 Ambil gambar dari kamera
  Future<void> _pickFromCamera() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

  // ▶️ Putar video contoh dari URL
  Future<void> _playSampleVideo() async {
    const sampleUrl =
        'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4'; // ganti dengan URL video kamu
    _videoController = VideoPlayerController.networkUrl(Uri.parse(sampleUrl))
      ..initialize().then((_) {
        setState(() {});
        _videoController!.play();
      });
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F4FF),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Dashboard Media',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Tombol Galeri
              ElevatedButton.icon(
                onPressed: _pickFromGallery,
                icon: const Icon(Icons.photo_library),
                label: const Text('Pilih dari Galeri'),
              ),
              const SizedBox(height: 10),

              // Tombol Kamera
              ElevatedButton.icon(
                onPressed: _pickFromCamera,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Ambil Gambar dari Kamera'),
              ),
              const SizedBox(height: 20),

              // Tampilkan gambar jika ada
              if (_imageFile != null)
                Column(
                  children: [
                    Image.file(_imageFile!, height: 200),
                    const SizedBox(height: 8),
                    Text(
                      'Gambar berhasil dimuat!',
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                )
              else
                const Text('Belum ada gambar'),

              const SizedBox(height: 20),

              // Tombol Putar Video
              ElevatedButton.icon(
                onPressed: _playSampleVideo,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Putar Video Contoh'),
              ),
              const SizedBox(height: 10),

              // Tampilkan video jika ada
              if (_videoController != null && _videoController!.value.isInitialized)
                AspectRatio(
                  aspectRatio: _videoController!.value.aspectRatio,
                  child: VideoPlayer(_videoController!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

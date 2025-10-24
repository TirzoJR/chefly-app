import 'package:chefly_app/auth_gate.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoSplashScreen extends StatefulWidget {
  const VideoSplashScreen({super.key});

  @override
  State<VideoSplashScreen> createState() => _VideoSplashScreenState();
}

class _VideoSplashScreenState extends State<VideoSplashScreen> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeVideoPlayer();
  }

  void _initializeVideoPlayer() async {
    // Usamos 'assets/intro.mp4' basado en tu última imagen
    _controller = VideoPlayerController.asset('assets/intro.mp4');

    try {
      await _controller.initialize();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });

        await _controller.play();

        _controller.addListener(_videoListener);
      }
    } catch (e) {
      print("Error al inicializar o reproducir el video: $e");
      _navigateToNextScreen();
    }
  }

  void _videoListener() {
    if (_controller.value.isInitialized && _controller.value.position >= _controller.value.duration) {
      _navigateToNextScreen();
    }
  }

  void _navigateToNextScreen() {
    if (mounted) {
      _controller.removeListener(_videoListener);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const AuthGate()),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _isInitialized
          ? SizedBox.expand( // Ocupa toda la pantalla
        child: FittedBox(
          fit: BoxFit.cover, // <--- Esta línea asegura que llene el espacio, incluso si hay que recortar.
          child: SizedBox(
            width: _controller.value.size.width,
            height: _controller.value.size.height,
            child: VideoPlayer(_controller),
          ),
        ),
      )
          : const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );
  }}
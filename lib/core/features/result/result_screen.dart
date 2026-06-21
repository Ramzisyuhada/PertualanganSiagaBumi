import 'package:flutter/material.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/audio_narration_button.dart';

class ResultScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil'),
        actions: const [
          AudioNarrationButton(
            assetPath: 'assets/sounds/narasi/quiz_passed.mp3',
            tooltip: 'Dengarkan ucapan selamat',
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.emoji_events, size: 100, color: Colors.amber),
            Text("Selamat!"),
            Text("Siswa Tangguh Bencana"),
          ],
        ),
      ),
    );
  }
}

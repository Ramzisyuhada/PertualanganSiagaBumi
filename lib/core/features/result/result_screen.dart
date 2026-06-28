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
            assetPath: 'assets/sounds/narasi/quiz_passed.m4a',
            tooltip: 'Dengarkan ucapan selamat',
            autoPlay: true,
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.workspace_premium_rounded, size: 100, color: Colors.amber),
            const Text("Selamat!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            const Text("Kamu telah menjadi Siswa Tangguh Bencana."),
          ],
        ),
      ),
    );
  }
}

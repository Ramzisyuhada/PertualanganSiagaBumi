import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/app_logo.dart';
import 'package:petualangansiagabumi/core/utils/game_provider.dart';
import 'package:petualangansiagabumi/core/utils/providers.dart';
import '../home_map/map_screen.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/audio_narration_button.dart';

class GameOverScreen extends ConsumerWidget {
  const GameOverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFE0E0),
        foregroundColor: const Color(0xFFC62828),
        titleTextStyle: const TextStyle(
          color: Color(0xFFC62828),
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLogo(size: 28),
            SizedBox(width: 10),
            Text('Game Over'),
          ],
        ),
        actions: const [
          AudioNarrationButton(
            assetPath: 'assets/sounds/narasi/game_over.m4a',
            tooltip: 'Dengarkan pesan semangat',
            autoPlay: true,
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFE0E0),
              Color(0xFFFFF3F3),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              /// 💔 ICON ANIMASI
              Icon(Icons.favorite, size: 100, color: Colors.red)
                  .animate(onPlay: (controller) => controller.repeat())
                  .scale(
                    duration: 800.ms,
                    begin: const Offset(1, 1),
                    end: const Offset(1.2, 1.2),
                  )
                  .then()
                  .scale(
                    duration: 800.ms,
                    begin: const Offset(1.2, 1.2),
                    end: const Offset(1, 1),
                  ),

              const SizedBox(height: 20),

              /// TITLE
              const Text(
                "Kesempatanmu habis",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              /// SUBTITLE
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  "Tidak apa-apa. Kamu bisa mulai lagi dan mencoba strategi lain.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
              ),

              const SizedBox(height: 30),

              /// 📊 STATS CARD
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 30),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    Text("XP terkumpul: ${game.xp}"),
                    const SizedBox(height: 5),
                    Text("Tahap terakhir: ${game.level}"),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              /// Tombol mulai ulang
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  backgroundColor: Colors.red,
                ),
                onPressed: () async {
                  await ref.read(audioControllerProvider).stopNarration();
                  // Isi ulang nyawa supaya bisa langsung mencoba lagi.
                  ref.read(gameProvider.notifier).gameOverButKeepProgress();
                  if (!context.mounted) return;
                  Navigator.pop(context);
                },
                child: const Text(
                  "Lanjutkan dari Pos Terakhir",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),

              const SizedBox(height: 12),

              /// 🗺️ BACK TO MAP (SECONDARY)
              TextButton(
                onPressed: () async {
                  await ref.read(audioControllerProvider).stopNarration();
                  ref
                      .read(gameProvider.notifier)
                      .gameOverButKeepProgress();
                  if (!context.mounted) return;

                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const MapScreen()),
                    (route) => false,
                  );
                },
                child: const Text(
                  "Kembali ke Peta",
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

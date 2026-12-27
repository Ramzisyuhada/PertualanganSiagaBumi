import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/audio_narration_button.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),

      body: Column(
        children: [

          /// 🌈 HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF4CAF50),
                  Color(0xFF81C784),
                ],
              ),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(30),
              ),
            ),
            child: Column(
              children: [

                /// BACK
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const AudioNarrationButton(
                      assetPath: 'assets/sounds/narasi/about.m4a',
                      tooltip: 'Dengarkan tentang aplikasi',
                      autoPlay: true,
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                /// LOGO
                ClipOval(
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: Transform.scale(
                        scale: 1.6,
                        child: Image.asset("assets/game/Logo.png"),
                      ),
                    ),
                  ),
                )
                    .animate()
                    .scale(duration: 500.ms, curve: Curves.elasticOut)
                    .fadeIn(),

                const SizedBox(height: 10),

                const Text(
                  "Petualang Siaga Bumi",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const Text(
                  "Edukasi Mitigasi Bencana",
                  style: TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 10),

                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "Versi 1.0",
                    style: TextStyle(color: Colors.white),
                  ),
                )
              ],
            ),
          ),

          /// 📜 CONTENT
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [

                _featureCard(
                  icon: Icons.lightbulb,
                  title: "Konsep Aplikasi",
                  content:
                      "Aplikasi ini menggunakan pendekatan gamifikasi untuk membantu siswa belajar mitigasi bencana secara interaktif dan menyenangkan.",
                  color: Colors.orange,
                ),

                _featureCard(
                  icon: Icons.flag,
                  title: "Tujuan",
                  content:
                      "Meningkatkan kesadaran siswa terhadap bencana dan membangun kesiapsiagaan melalui simulasi dan permainan edukatif.",
                  color: Colors.blue,
                ),

                _featureCard(
                  icon: Icons.videogame_asset,
                  title: "Fitur Utama",
                  content:
                      "• Materi interaktif\n"
                      "• Pilah dan pasangkan kartu\n"
                      "• Skenario tanggap bencana\n"
                      "• Kuis kesiapsiagaan\n"
                      "• Sertifikat pencapaian",
                  color: Colors.green,
                ),

                _teamCard(
                  icon: Icons.school_rounded,
                  title: "Tim Peneliti",
                  color: Colors.purple,
                  members: const [
                    ("Drs. Fadloli, M.Pd", " Prodi PGSD FKIP Universitas Terbuka"),
                    ("Gunawan Wiradharma, S.Pd., S.I.Kom., M.Si., M.Hum.",
                        "Prodi Ilmu Komunikasi FHISIP, Universitas Terbuka"),
                    ("Mario Aditya Prasetyo, S.Pd., S.I.Kom.",
                        "Pascasarjana Ilmu Komunikasi FISIP, Universitas Indonesia"),
                  ],
                ),

                _teamCard(
                  icon: Icons.code_rounded,
                  title: "Tim Pengembang",
                  color: Colors.teal,
                  members: const [
                    ("Zaenab Diah Febriani", null),
                    ("Eriel Dantes", null),
                    ("Galih Ashari R.", null),
                    ("Ramzi Syuhada", null),
                  ],
                ),

                const SizedBox(height: 10),

                Center(
                  child: Text(
                    "© 2025–2026 Petualang Siaga Bumi\nLPPM Universitas Terbuka",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _teamCard({
    required IconData icon,
    required String title,
    required Color color,
    required List<(String, String?)> members,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color.withValues(alpha: 0.15), Colors.white]),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 10),
          for (final (i, m) in members.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.2), shape: BoxShape.circle),
                    child: Text('${i + 1}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                        if (m.$2 != null)
                          Text(m.$2!, style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.2);
  }

  Widget _featureCard({
    required IconData icon,
    required String title,
    required String content,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.15),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6)
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 6),
                Text(content),
              ],
            ),
          )
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.2);
  }
}

import 'package:flutter/material.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/audio_narration_button.dart';

class PPTScreen extends StatefulWidget {
  const PPTScreen({super.key});

  @override
  State<PPTScreen> createState() => _PPTScreenState();
}

class _PPTScreenState extends State<PPTScreen> {
  static const List<String> slideAssets = [
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0001.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0002.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0003.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0004.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0005.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0006.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0007.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0008.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0009.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0010.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0011.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0012.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0013.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0014.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0015.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0016.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0017.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0018.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0019.jpg',
    'assets/ppt/BELAJAR SIAGA BENCANA_page-0020.jpg',
  ];

  final PageController pageController = PageController();
  int currentPage = 0;

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        title: const Text("Materi PPT"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: const [
          AudioNarrationButton(
            assetPath: 'assets/sounds/narasi/ppt_intro.m4a',
            tooltip: 'Dengarkan pengantar materi',
            autoPlay: true,
          ),
        ],
      ),

      body: Stack(
        children: [
          PageView.builder(
            controller: pageController,
            itemCount: slideAssets.length,
            onPageChanged: (page) {
              setState(() {
                currentPage = page;
              });
            },
            itemBuilder: (context, index) {
              return Container(
                color: Colors.black,
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: InteractiveViewer(
                    minScale: 1,
                    maxScale: 4,
                    child: Image.asset(
                      slideAssets[index],
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                      // Slide asli 3000 px; cukup didekode 1600 px agar
                      // hemat memori di HP dengan RAM kecil.
                      cacheWidth: 1600,
                    ),
                  ),
                ),
              );
            },
          ),
          Positioned(
            top: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "${currentPage + 1} / ${slideAssets.length}",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FloatingActionButton(
                  heroTag: "prev",
                  backgroundColor: Colors.deepPurple,
                  onPressed: currentPage > 0
                      ? () {
                          pageController.previousPage(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          );
                        }
                      : null,
                  child: const Icon(Icons.arrow_back),
                ),
                FloatingActionButton(
                  heroTag: "next",
                  backgroundColor: Colors.deepPurple,
                  onPressed: currentPage < slideAssets.length - 1
                      ? () {
                          pageController.nextPage(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          );
                        }
                      : null,
                  child: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

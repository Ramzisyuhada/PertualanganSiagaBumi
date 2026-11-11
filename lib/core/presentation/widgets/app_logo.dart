import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: FittedBox(
          fit: BoxFit.cover,
          child: Transform.scale(
            scale: 1.6,
            child: Image.asset('assets/game/Logo.png'),
          ),
        ),
      ),
    );
  }
}
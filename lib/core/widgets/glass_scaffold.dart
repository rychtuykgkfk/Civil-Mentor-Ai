import 'package:flutter/material.dart';
import 'animated_background.dart';

class GlassScaffold extends StatelessWidget {
  final Widget child;

  const GlassScaffold({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBackground(
        child: SafeArea(
          child: child,
        ),
      ),
    );
  }
}
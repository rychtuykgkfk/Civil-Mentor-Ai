import 'package:flutter/material.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;

    String greeting;

    if (hour < 12) {
      greeting = "Good Morning ☀";
    } else if (hour < 17) {
      greeting = "Good Afternoon 🌤";
    } else {
      greeting = "Good Evening 🌙";
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          "Civil Mentor AI",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 34,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          "Government Polytechnic Thane",
          style: TextStyle(
            color: Colors.white54,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}
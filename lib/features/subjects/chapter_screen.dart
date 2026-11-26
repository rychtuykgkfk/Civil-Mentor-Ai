import 'package:flutter/material.dart';

import '../../core/widgets/animated_background.dart';
import '../../core/widgets/glass_card.dart';

class ChapterScreen extends StatelessWidget {
  final String chapterName;

  const ChapterScreen({
    super.key,
    required this.chapterName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  chapterName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  "Learning Hub",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 30),

                _buildCard(
                  icon: Icons.description,
                  color: Colors.blue,
                  title: "Study Notes",
                ),

                const SizedBox(height: 18),

                _buildCard(
                  icon: Icons.smart_toy,
                  color: Colors.deepPurple,
                  title: "Ask AI",
                ),

                const SizedBox(height: 18),

                _buildCard(
                  icon: Icons.quiz,
                  color: Colors.orange,
                  title: "Quiz",
                ),

                const SizedBox(height: 18),

                _buildCard(
                  icon: Icons.play_circle_fill,
                  color: Colors.red,
                  title: "Video Lecture",
                ),

                const SizedBox(height: 18),

                _buildCard(
                  icon: Icons.picture_as_pdf,
                  color: Colors.green,
                  title: "Previous Year Questions",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required Color color,
    required String title,
  }) {
    return GlassCard(
      onTap: () {},
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: color.withOpacity(.2),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios,
            color: Colors.white70,
            size: 18,
          ),
        ],
      ),
    );
  }
}
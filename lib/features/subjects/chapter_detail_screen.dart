import 'package:flutter/material.dart';
import 'study_notes_screen.dart';

class ChapterDetailScreen extends StatelessWidget {
  final String chapterTitle;

  const ChapterDetailScreen({
    super.key,
    required this.chapterTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: Text(chapterTitle),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildMenuCard(
              context,
              icon: Icons.menu_book_rounded,
              title: "Study Notes",
              subtitle: "Read complete chapter notes",
              color: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StudyNotesScreen(
                      chapterTitle: chapterTitle,
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 18),

            _buildMenuCard(
              context,
              icon: Icons.smart_toy_rounded,
              title: "Ask AI",
              subtitle: "Ask doubts instantly",
              color: Colors.purple,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("AI Tutor coming soon"),
                  ),
                );
              },
            ),

            const SizedBox(height: 18),

            _buildMenuCard(
              context,
              icon: Icons.quiz_rounded,
              title: "Quiz",
              subtitle: "Practice MCQs",
              color: Colors.orange,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Quiz coming soon"),
                  ),
                );
              },
            ),

            const SizedBox(height: 18),

            _buildMenuCard(
              context,
              icon: Icons.picture_as_pdf_rounded,
              title: "PDF Notes",
              subtitle: "Download PDF notes",
              color: Colors.red,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("PDF Notes coming soon"),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      color: const Color(0xFF1E293B),
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(18),
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: color.withValues(alpha: 0.20),
          child: Icon(
            icon,
            color: color,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: Colors.white70,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          color: Colors.white,
          size: 18,
        ),
        onTap: onTap,
      ),
    );
  }
}
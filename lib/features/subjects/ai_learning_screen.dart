import 'package:flutter/material.dart';

class AILearningScreen extends StatelessWidget {
  final String chapterName;

  const AILearningScreen({
    super.key,
    required this.chapterName,
  });

  @override
  Widget build(BuildContext context) {
    final features = [
      {
        "title": "AI Explanation",
        "icon": Icons.smart_toy,
        "color": Colors.blue,
      },
      {
        "title": "Diagrams",
        "icon": Icons.architecture,
        "color": Colors.orange,
      },
      {
        "title": "Video Lecture",
        "icon": Icons.play_circle_fill,
        "color": Colors.red,
      },
      {
        "title": "Notes",
        "icon": Icons.menu_book,
        "color": Colors.green,
      },
      {
        "title": "Important Questions",
        "icon": Icons.help_outline,
        "color": Colors.purple,
      },
      {
        "title": "Quiz",
        "icon": Icons.quiz,
        "color": Colors.teal,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(chapterName),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: features.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemBuilder: (context, index) {
            final item = features[index];

            return Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("${item["title"]} coming soon 🚀"),
                    ),
                  );
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor:
                          (item["color"] as Color).withValues(alpha: 0.15),
                      child: Icon(
                        item["icon"] as IconData,
                        size: 30,
                        color: item["color"] as Color,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      item["title"] as String,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

import '../../core/widgets/animated_background.dart';
import '../../core/widgets/glass_card.dart';
import 'subject_detail_screen.dart';

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final subjects = [
      {
        "title": "Theory of Structure",
        "icon": Icons.architecture,
        "color": Colors.blue,
        "chapters": "6 Chapters",
      },
      {
        "title": "Environmental Engineering",
        "icon": Icons.public,
        "color": Colors.green,
        "chapters": "8 Chapters",
      },
      {
        "title": "Transportation Engineering",
        "icon": Icons.route,
        "color": Colors.orange,
        "chapters": "7 Chapters",
      },
      {
        "title": "Construction Management",
        "icon": Icons.engineering,
        "color": Colors.purple,
        "chapters": "6 Chapters",
      },
      {
        "title": "Civil Engineering Drawing",
        "icon": Icons.draw,
        "color": Colors.red,
        "chapters": "5 Chapters",
      },
      {
        "title": "Emerging Trends in Civil Engineering",
        "icon": Icons.auto_awesome,
        "color": Colors.teal,
        "chapters": "4 Chapters",
      },
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  "📚 Semester 5",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  "Choose a subject to start learning",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 25),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.08),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const TextField(
                    style: TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      prefixIcon: Icon(
                        Icons.search,
                        color: Colors.white70,
                      ),
                      hintText: "Search Subject...",
                      hintStyle: TextStyle(
                        color: Colors.white54,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Expanded(
                  child: ListView.builder(
                    itemCount: subjects.length,
                    itemBuilder: (context, index) {
                      final subject = subjects[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: GlassCard(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SubjectDetailScreen(
                                  subjectName: subject["title"] as String,
                                ),
                              ),
                            );
                          },
                          child: Row(
                            children: [

                              Container(
                                height: 65,
                                width: 65,
                                decoration: BoxDecoration(
                                  color: (subject["color"] as Color)
                                      .withOpacity(.18),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Icon(
                                  subject["icon"] as IconData,
                                  color: subject["color"] as Color,
                                  size: 34,
                                ),
                              ),

                              const SizedBox(width: 18),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [

                                    Text(
                                      subject["title"] as String,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    Text(
                                      subject["chapters"] as String,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.white70,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
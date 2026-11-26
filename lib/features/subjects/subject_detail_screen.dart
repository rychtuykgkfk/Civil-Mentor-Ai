import 'package:flutter/material.dart';

import '../../core/widgets/animated_background.dart';
import '../../core/widgets/glass_card.dart';
import 'chapter_screen.dart';

class SubjectDetailScreen extends StatelessWidget {
  final String subjectName;

  const SubjectDetailScreen({
    super.key,
    required this.subjectName,
  });

  List<String> getChapters() {
    switch (subjectName) {
      case "Theory of Structure":
        return [
          "Chapter 1 - Slope and Deflection",
          "Chapter 2 - Fixed Beam",
          "Chapter 3 - Continuous Beam",
          "Chapter 4 - Moment Distribution Method",
          "Chapter 5 - Simple Trusses",
        ];

      default:
        return [
          "Chapter 1",
          "Chapter 2",
          "Chapter 3",
          "Chapter 4",
          "Chapter 5",
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final chapters = getChapters();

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
                  icon: const Icon(Icons.arrow_back,color: Colors.white),
                  onPressed: (){
                    Navigator.pop(context);
                  },
                ),

                const SizedBox(height: 10),

                Text(
                  subjectName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  "Semester 5",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 25),

                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      const Text(
                        "Course Progress",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),

                      const SizedBox(height: 15),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: const LinearProgressIndicator(
                          value: 0.0,
                          minHeight: 10,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "${chapters.length} Chapters",
                        style: const TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  "Chapters",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: ListView.builder(
                    itemCount: chapters.length,
                    itemBuilder: (context,index){

                      return Padding(
                        padding: const EdgeInsets.only(bottom:18),
                        child: GlassCard(
                          onTap: (){
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChapterScreen(
                                  chapterName: chapters[index],
                                ),
                              ),
                            );
                          },
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue.withOpacity(.2),
                              child: Text(
                                "${index+1}",
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            title: Text(
                              chapters[index],
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: const Text(
                              "Notes • AI • Quiz",
                              style: TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.white70,
                              size: 18,
                            ),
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
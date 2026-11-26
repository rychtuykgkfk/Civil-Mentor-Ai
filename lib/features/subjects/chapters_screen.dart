import 'package:flutter/material.dart';
import 'ai_learning_screen.dart';

class ChaptersScreen extends StatelessWidget {
  final String subjectName;

  const ChaptersScreen({
    super.key,
    required this.subjectName,
  });

  List<Map<String, dynamic>> getChapters() {
    switch (subjectName) {
      case "Theory of Structure":
        return [
          {"title": "Simple Stress & Strain", "progress": 0.00},
          {"title": "Shear Force & Bending Moment", "progress": 0.00},
          {"title": "Trusses", "progress": 0.00},
          {"title": "Deflection of Beams", "progress": 0.00},
          {"title": "Columns", "progress": 0.00},
          {"title": "Arches", "progress": 0.00},
        ];

      case "Water Resource Engineering":
        return [
          {"title": "Hydrology", "progress": 0.00},
          {"title": "Runoff", "progress": 0.00},
          {"title": "Reservoirs", "progress": 0.00},
          {"title": "Dams", "progress": 0.00},
          {"title": "Canals", "progress": 0.00},
          {"title": "Irrigation", "progress": 0.00},
        ];

      case "Road Traffic Engineering":
        return [
          {"title": "Traffic Surveys", "progress": 0.00},
          {"title": "Road Signs & Markings", "progress": 0.00},
          {"title": "Traffic Control", "progress": 0.00},
          {"title": "Intersection Design", "progress": 0.00},
          {"title": "Parking Studies", "progress": 0.00},
        ];

      case "Emerging Trends in Civil Engineering":
        return [
          {"title": "Green Buildings", "progress": 0.00},
          {"title": "Building Information Modeling", "progress": 0.00},
          {"title": "Smart Cities", "progress": 0.00},
          {"title": "3D Printing", "progress": 0.00},
          {"title": "Modern Construction Materials", "progress": 0.00},
        ];

      case "Entrepreneurship Development & Startups":
        return [
          {"title": "Entrepreneurship", "progress": 0.00},
          {"title": "Business Planning", "progress": 0.00},
          {"title": "Startup Funding", "progress": 0.00},
          {"title": "Marketing", "progress": 0.00},
          {"title": "Government Schemes", "progress": 0.00},
        ];

      case "Seminar & Project Initiation Course":
        return [
          {"title": "Project Selection", "progress": 0.00},
          {"title": "Literature Review", "progress": 0.00},
          {"title": "Seminar Presentation", "progress": 0.00},
          {"title": "Report Writing", "progress": 0.00},
        ];

      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final chapters = getChapters();

    return Scaffold(
      appBar: AppBar(
        title: Text(subjectName),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: chapters.length,
        itemBuilder: (context, index) {
          final chapter = chapters[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AILearningScreen(
                      chapterName: chapter["title"] as String,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: Colors.blue.shade100,
                          child: Text(
                            "${index + 1}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Text(
                            chapter["title"] as String,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 18),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: chapter["progress"] as double,
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "${((chapter["progress"] as double) * 100).toInt()}% Completed",
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
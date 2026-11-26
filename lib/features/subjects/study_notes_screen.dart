import 'package:flutter/material.dart';

class StudyNotesScreen extends StatelessWidget {
  final String chapterTitle;

  const StudyNotesScreen({
    super.key,
    required this.chapterTitle,
  });

  String getNotes() {
    switch (chapterTitle) {
      case 'Types of Structures':
        return '''
Definition:
A structure is an arrangement of connected members designed to resist loads safely.

Classification:
• Load Bearing Structure
• Framed Structure
• RCC Structure
• Steel Structure

Important Exam Points:
• Load bearing walls transfer loads directly to the foundation.
• Framed structures are suitable for multi-storey buildings.
• RCC structures are most commonly used in civil engineering.
''';

      case 'Support Reactions':
        return '''
Types of Supports:
• Roller Support
• Hinged Support
• Fixed Support

Key Formula:
ΣV = 0
ΣH = 0
ΣM = 0

Important Exam Points:
• Roller support provides one reaction.
• Hinged support provides two reactions.
• Fixed support provides three reactions.
''';

      case 'Simple Stresses and Strains':
        return '''
Stress:
Force per unit area.

Formula:
Stress = P / A

Strain:
Change in length / Original length

Hooke’s Law:
Stress ∝ Strain within elastic limit.

Important Exam Points:
• Unit of stress is N/mm².
• Tensile, compressive and shear stresses are important.
• Young’s modulus is frequently asked in MSBTE exams.
''';

      case 'Shear Force and Bending Moment':
        return '''
Shear Force:
Algebraic sum of vertical forces on one side of a section.

Bending Moment:
Algebraic sum of moments about a section.

Important Exam Points:
• Draw SFD before BMD.
• Maximum bending moment occurs where shear force is zero.
• Positive bending produces sagging.
''';

      case 'Analysis of Trusses':
        return '''
Methods:
• Method of Joints
• Method of Sections

Important Exam Points:
• Assume all members are pin-jointed.
• Members carry only axial forces.
• Tension and compression must be identified correctly.
''';

      default:
        return '''
Notes for this chapter will be added soon.

You can continue building the AI Tutor, Quiz, and PDF features for this chapter.
''';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: Text(chapterTitle),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  getNotes(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    height: 1.7,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.smart_toy),
                  label: const Text('Explain with AI'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 56),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
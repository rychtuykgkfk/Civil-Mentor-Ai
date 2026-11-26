import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/navigation/navigation_screen.dart';

class CivilMentorAI extends StatelessWidget {
  const CivilMentorAI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Civil Mentor AI',
      theme: AppTheme.lightTheme,
      home: const NavigationScreen(),
    );
  }
}
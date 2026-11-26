import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../core/widgets/animated_background.dart';
import '../../core/widgets/glass_card.dart';
import 'dart:io';

class VisualExplainerScreen extends StatefulWidget {
  final String? initialConcept;

  final List<File> selectedImages;

  const VisualExplainerScreen({
    super.key,
    this.initialConcept,
    this.selectedImages =
        const [],
  });

  @override
  State<VisualExplainerScreen>
      createState() =>
          _VisualExplainerScreenState();
}

class _VisualExplainerScreenState
    extends State<VisualExplainerScreen>
    with TickerProviderStateMixin {
  final TextEditingController _conceptController =
      TextEditingController();

  final FlutterTts _flutterTts = FlutterTts();

  late AnimationController _teacherController;
  late AnimationController _boardController;
  late AnimationController _diagramController;

  String selectedLanguage = 'English';

  String selectedAspectRatio = '16:9';

final Map<String, double> aspectRatios = {
  '16:9 (Widescreen)': 16 / 9,
  '16:10 (Wide)': 16 / 10,
  '9:16 (Vertical)': 9 / 16,
  '1:1 (Square)': 1,
};

  bool isGenerated = false;
  bool isPlaying = false;
  bool isSpeaking = false;

  int currentScene = 0;

  List<LessonScene> scenes = [];

  final List<String> languages = [
    'English',
    'Hindi',
    'Marathi',
    'Hinglish',
  ];

  @override
  void initState() {
    super.initState();

    if (widget.initialConcept != null &&
        widget.initialConcept!.trim().isNotEmpty) {
      _conceptController.text =
          widget.initialConcept!.trim();
    }

    _teacherController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _boardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _diagramController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _configureTts();
  }

  Future<void> _configureTts() async {
    await _flutterTts.awaitSpeakCompletion(true);

    await _flutterTts.setSpeechRate(0.42);
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setVolume(1.0);

    _flutterTts.setStartHandler(() {
      if (!mounted) return;

      setState(() {
        isSpeaking = true;
      });
    });

    _flutterTts.setCompletionHandler(() async {
      if (!mounted) return;

      setState(() {
        isSpeaking = false;
      });

      if (!isPlaying || !isGenerated) {
        return;
      }

      await Future.delayed(
        const Duration(milliseconds: 450),
      );

      if (!mounted || !isPlaying) {
        return;
      }

      if (currentScene < scenes.length - 1) {
        await _goToScene(
          currentScene + 1,
          speak: true,
        );
      } else {
        setState(() {
          isPlaying = false;
        });

        _teacherController.stop();
      }
    });

    _flutterTts.setCancelHandler(() {
      if (!mounted) return;

      setState(() {
        isSpeaking = false;
      });
    });
  }

  Future<void> _setLanguage() async {
    switch (selectedLanguage) {
      case 'Hindi':
        await _flutterTts.setLanguage('hi-IN');
        break;

      case 'Marathi':
        await _flutterTts.setLanguage('mr-IN');
        break;

      case 'Hinglish':
        // Hinglish is spoken using the Hindi voice.
        await _flutterTts.setLanguage('hi-IN');
        break;

      default:
        await _flutterTts.setLanguage('en-IN');
    }
  }

  Future<void> generateLesson() async {
    final concept =
        _conceptController.text.trim();

    if (concept.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter a concept first.',
          ),
        ),
      );
      return;
    }

    await _flutterTts.stop();

    setState(() {
      scenes = _createLesson(
        concept,
        selectedLanguage,
      );

      currentScene = 0;
      isGenerated = true;
      isPlaying = true;
      isSpeaking = false;
    });

    _teacherController.repeat(
      reverse: true,
    );

    _animateScene();

    await _speakCurrentScene();
  }

  void _animateScene() {
    _boardController
      ..reset()
      ..forward();

    _diagramController
      ..reset()
      ..forward();
  }

  Future<void> _speakCurrentScene() async {
    if (scenes.isEmpty ||
        !isPlaying ||
        !mounted) {
      return;
    }

    await _setLanguage();

    final narration =
        scenes[currentScene].narration;

    await _flutterTts.speak(
      narration,
    );
  }

  Future<void> _goToScene(
    int index, {
    required bool speak,
  }) async {
    if (index < 0 ||
        index >= scenes.length) {
      return;
    }

    await _flutterTts.stop();

    if (!mounted) return;

    setState(() {
      currentScene = index;
    });

    _animateScene();

    if (speak && isPlaying) {
      await _speakCurrentScene();
    }
  }

  Future<void> nextScene() async {
    if (currentScene >=
        scenes.length - 1) {
      return;
    }

    await _goToScene(
      currentScene + 1,
      speak: true,
    );
  }

  Future<void> previousScene() async {
    if (currentScene <= 0) {
      return;
    }

    await _goToScene(
      currentScene - 1,
      speak: true,
    );
  }

  Future<void> pauseLesson() async {
    setState(() {
      isPlaying = false;
      isSpeaking = false;
    });

    _teacherController.stop();

    await _flutterTts.stop();
  }

  Future<void> playLesson() async {
    if (!isGenerated ||
        scenes.isEmpty) {
      return;
    }

    setState(() {
      isPlaying = true;
    });

    _teacherController.repeat(
      reverse: true,
    );

    await _speakCurrentScene();
  }

  Future<void> replayLesson() async {
    if (!isGenerated ||
        scenes.isEmpty) {
      return;
    }

    await _flutterTts.stop();

    setState(() {
      currentScene = 0;
      isPlaying = true;
    });

    _teacherController.repeat(
      reverse: true,
    );

    _animateScene();

    await _speakCurrentScene();
  }

  List<LessonScene> _createLesson(
    String concept,
    String language,
  ) {
    final lower =
        concept.toLowerCase();

    final isBeam =
        lower.contains('beam') ||
            lower.contains('fixed');

    if (isBeam) {
      return _beamLesson(
        concept,
        language,
      );
    }

    return _generalLesson(
      concept,
      language,
    );
  }

  List<LessonScene> _beamLesson(
    String concept,
    String language,
  ) {
    return [
      LessonScene(
        title: concept,
        boardText:
            _text(
          language,
          'Introduction to $concept',
          '$concept का परिचय',
          '$concept ची ओळख',
          'Aaj hum $concept ko samjhenge.',
        ),
        narration:
            _text(
          language,
          'Today we will understand $concept step by step.',
          'आज हम $concept को step by step समझेंगे।',
          'आज आपण $concept टप्प्याटप्प्याने समजून घेऊ.',
          'Aaj hum $concept ko step by step samjhenge.',
        ),
        diagram: DiagramType.title,
      ),

      LessonScene(
        title: 'Beam and Supports',
        boardText:
            _text(
          language,
          'The beam is supported at both ends.',
          'बीम दोनों सिरों पर supported है।',
          'बीम दोन्ही टोकांना आधारलेला आहे.',
          'Beam dono ends par supported hai.',
        ),
        narration:
            _text(
          language,
          'First observe the beam and its supports.',
          'सबसे पहले beam और उसके supports को देखिए।',
          'सर्वप्रथम बीम आणि त्याचे आधार पाहूया.',
          'Sabse pehle beam aur uske supports ko dekhiye.',
        ),
        diagram: DiagramType.supportedBeam,
      ),

      LessonScene(
        title: 'First Load',
        boardText:
            _text(
          language,
          'A downward load of 10 kN is applied.',
          '10 kN का downward load लगाया जाता है।',
          '10 kN चा खालील दिशेचा भार लागू होतो.',
          'Ab 10 kN ka downward load apply hota hai.',
        ),
        narration:
            _text(
          language,
          'Now a 10 kilonewton load acts downward on the beam.',
          'अब beam पर 10 kilonewton का भार नीचे की ओर लगता है।',
          'आता बीमवर 10 kilonewton चा भार खालील दिशेने लागू होतो.',
          'Ab beam par 10 kilonewton ka load neeche ki direction mein lagta hai.',
        ),
        diagram: DiagramType.oneLoad,
      ),

      LessonScene(
        title: 'Second Load',
        boardText:
            _text(
          language,
          'Another load of 20 kN is added.',
          '20 kN का दूसरा load लगाया जाता है।',
          '20 kN चा दुसरा भार जोडला जातो.',
          'Ab 20 kN ka second load add hota hai.',
        ),
        narration:
            _text(
          language,
          'A second load of 20 kilonewtons is now added.',
          'अब 20 kilonewton का दूसरा भार लगाया जाता है।',
          'आता 20 kilonewton चा दुसरा भार जोडला जातो.',
          'Ab 20 kilonewton ka second load add hota hai.',
        ),
        diagram: DiagramType.twoLoads,
      ),

      LessonScene(
        title: 'Support Reactions',
        boardText:
            _text(
          language,
          'The supports develop upward reactions.',
          'Supports ऊपर की ओर reactions देते हैं।',
          'आधार वरच्या दिशेने प्रतिक्रिया निर्माण करतात.',
          'Supports upward reactions provide karte hain.',
        ),
        narration:
            _text(
          language,
          'The supports create upward reactions to maintain equilibrium.',
          'Equilibrium बनाए रखने के लिए supports upward reactions देते हैं।',
          'समतोल राखण्यासाठी आधार वरच्या दिशेने प्रतिक्रिया निर्माण करतात.',
          'Equilibrium maintain karne ke liye supports upward reactions dete hain.',
        ),
        diagram: DiagramType.reactions,
      ),

      LessonScene(
        title: 'Beam Deflection',
        boardText:
            _text(
          language,
          'The beam bends because of the applied loads.',
          'Applied loads के कारण beam bend होती है।',
          'लागू भारामुळे बीम वाकतो.',
          'Applied loads ki wajah se beam bend hoti hai.',
        ),
        narration:
            _text(
          language,
          'Due to the applied loads, the beam undergoes deflection.',
          'Applied loads के कारण beam में deflection होता है।',
          'लागू भारामुळे बीममध्ये विक्षेप निर्माण होतो.',
          'Applied loads ki wajah se beam mein deflection hota hai.',
        ),
        diagram: DiagramType.deflection,
      ),

      LessonScene(
        title: 'Summary',
        boardText:
            _text(
          language,
          'Beam + Loads + Reactions + Deflection',
          'Beam + Loads + Reactions + Deflection',
          'बीम + भार + प्रतिक्रिया + विक्षेप',
          'Beam + Loads + Reactions + Deflection',
        ),
        narration:
            _text(
          language,
          'This completes the basic explanation of the concept.',
          'इस प्रकार concept की basic explanation पूरी होती है।',
          'अशा प्रकारे या संकल्पनेचे मूलभूत स्पष्टीकरण पूर्ण होते.',
          'Is tarah concept ki basic explanation complete hoti hai.',
        ),
        diagram: DiagramType.summary,
      ),
    ];
  }

  List<LessonScene> _generalLesson(
    String concept,
    String language,
  ) {
    return [
      LessonScene(
        title: concept,
        boardText:
            _text(
          language,
          'Introduction to $concept',
          '$concept का परिचय',
          '$concept ची ओळख',
          'Aaj hum $concept ko samjhenge.',
        ),
        narration:
            _text(
          language,
          'Today we will understand $concept in a simple way.',
          'आज हम $concept को आसान तरीके से समझेंगे।',
          'आज आपण $concept सोप्या पद्धतीने समजून घेऊ.',
          'Aaj hum $concept ko easy way mein samjhenge.',
        ),
        diagram: DiagramType.title,
      ),

      LessonScene(
        title: 'Main Idea',
        boardText:
            _text(
          language,
          'Understand the main principle.',
          'मुख्य principle को समझिए।',
          'मुख्य तत्त्व समजून घ्या.',
          'Main principle ko samjho.',
        ),
        narration:
            _text(
          language,
          'First, understand the main principle of this concept.',
          'सबसे पहले इस concept के main principle को समझिए।',
          'सर्वप्रथम या संकल्पनेचे मुख्य तत्त्व समजून घ्या.',
          'Sabse pehle is concept ka main principle samjho.',
        ),
        diagram: DiagramType.general,
      ),

      LessonScene(
        title: 'Summary',
        boardText:
            _text(
          language,
          'Review the important points.',
          'Important points को revise करें।',
          'महत्त्वाचे मुद्दे पुन्हा पाहा.',
          'Important points revise karo.',
        ),
        narration:
            _text(
          language,
          'Now review the important points once again.',
          'अब important points को एक बार फिर revise करें।',
          'आता महत्त्वाचे मुद्दे पुन्हा पाहा.',
          'Ab important points ek baar phir revise karo.',
        ),
        diagram: DiagramType.summary,
      ),
    ];
  }

  String _text(
    String language,
    String english,
    String hindi,
    String marathi,
    String hinglish,
  ) {
    switch (language) {
      case 'Hindi':
        return hindi;

      case 'Marathi':
        return marathi;

      case 'Hinglish':
        return hinglish;

      default:
        return english;
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();

    _conceptController.dispose();

    _teacherController.dispose();
    _boardController.dispose();
    _diagramController.dispose();

    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          Colors.transparent,
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(
                height: 10,
              ),

              const Text(
                '🎬 AI Animated Teacher',
                style: TextStyle(
                  color:
                      Colors.white,
                  fontSize: 25,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 4,
              ),

              const Text(
                'AI lesson with animated diagrams',
                style: TextStyle(
                  color:
                      Colors.white70,
                ),
              ),

              Expanded(
                child: ListView(
                  padding:
                      const EdgeInsets.all(
                    14,
                  ),
                  children: [
                    _buildInputCard(),

                    if (isGenerated) ...[
                      const SizedBox(
                        height: 18,
                      ),

                      _buildLessonPlayer(),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return GlassCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'What do you want to learn?',
            style: TextStyle(
              color:
                  Colors.white,
              fontSize: 17,
              fontWeight:
                  FontWeight.w600,
            ),
          ),

          const SizedBox(
            height: 12,
          ),

          TextField(
            controller:
                _conceptController,
            style:
                const TextStyle(
              color:
                  Colors.white,
            ),
            maxLines: 2,
            decoration:
                const InputDecoration(
              hintText:
                  'Example: Fixed Beam',
              hintStyle:
                  TextStyle(
                color:
                    Colors.white54,
              ),
              border:
                  OutlineInputBorder(),
            ),
          ),

          const SizedBox(
            height: 14,
          ),

          DropdownButtonFormField<
              String>(
            value:
                selectedLanguage,
            dropdownColor:
                const Color(
              0xFF16213E,
            ),
            style:
                const TextStyle(
              color:
                  Colors.white,
            ),
            decoration:
                const InputDecoration(
              labelText:
                  'Explanation language',
              labelStyle:
                  TextStyle(
                color:
                    Colors.white70,
              ),
              border:
                  OutlineInputBorder(),
            ),
            items:
                languages.map(
              (language) {
                return DropdownMenuItem<
                    String>(
                  value:
                      language,
                  child:
                      Text(
                    language,
                    style:
                        const TextStyle(
                      color:
                          Colors.white,
                    ),
                  ),
                );
              },
            ).toList(),
            onChanged:
                (value) {
              if (value ==
                  null) {
                return;
              }

              setState(() {
                selectedLanguage =
                    value;
              });
            },
          ),

          const SizedBox(
            height: 16,
          ),

          SizedBox(
            width:
                double.infinity,
            child:
                ElevatedButton.icon(
              onPressed:
                  generateLesson,
              icon:
                  const Icon(
                Icons
                    .play_circle_fill,
              ),
              label:
                  const Text(
                'Generate Animated Lesson',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonPlayer() {
    final scene =
        scenes[currentScene];

    return GlassCard(
      child: Column(
        children: [
          AspectRatio(
            aspectRatio:
                16 / 9,
            child:
                ClipRRect(
              borderRadius:
                  BorderRadius
                      .circular(
                18,
              ),
              child:
                  Stack(
                children: [
                  CustomPaint(
                    size:
                        Size.infinite,
                    painter:
                        ClassroomPainter(),
                  ),

                  _buildWhiteboard(
                    scene,
                  ),

                  _buildTeacher(),
                ],
              ),
            ),
          ),

          const SizedBox(
            height: 12,
          ),

          LinearProgressIndicator(
            value:
                (currentScene +
                        1) /
                    scenes
                        .length,
            minHeight:
                7,
          ),

          const SizedBox(
            height: 10,
          ),

          Text(
            '${scene.title} • '
            'Scene ${currentScene + 1}'
            ' of ${scenes.length}',
            textAlign:
                TextAlign.center,
            style:
                const TextStyle(
              color:
                  Colors.white,
              fontWeight:
                  FontWeight.w600,
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .spaceEvenly,
            children: [
              IconButton(
                onPressed:
                    currentScene ==
                            0
                        ? null
                        : previousScene,
                icon:
                    const Icon(
                  Icons
                      .skip_previous,
                  color:
                      Colors.white,
                ),
              ),

              FloatingActionButton(
                mini:
                    true,
                onPressed:
                    () async {
                  if (isPlaying) {
                    await pauseLesson();
                  } else {
                    await playLesson();
                  }
                },
                child:
                    Icon(
                  isPlaying
                      ? Icons.pause
                      : Icons
                          .play_arrow,
                ),
              ),

              IconButton(
                onPressed:
                    replayLesson,
                icon:
                    const Icon(
                  Icons.replay,
                  color:
                      Colors.white,
                ),
              ),

              IconButton(
                onPressed:
                    currentScene ==
                            scenes
                                    .length -
                                1
                        ? null
                        : nextScene,
                icon:
                    const Icon(
                  Icons
                      .skip_next,
                  color:
                      Colors.white,
                ),
              ),
            ],
          ),

          Text(
            isSpeaking
                ? '🔊 Teacher is explaining...'
                : isPlaying
                    ? '▶ Preparing narration...'
                    : '⏸ Lesson paused',
            style:
                TextStyle(
              color:
                  isSpeaking
                      ? Colors
                          .lightBlueAccent
                      : Colors
                          .white54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhiteboard(
    LessonScene scene,
  ) {
    return Positioned(
      top:
          18,
      left:
          18,
      right:
          105,
      bottom:
          34,
      child:
          ScaleTransition(
        scale:
            CurvedAnimation(
          parent:
              _boardController,
          curve:
              Curves.easeOutBack,
        ),
        child:
            Container(
          padding:
              const EdgeInsets
                  .all(
            12,
          ),
          decoration:
              BoxDecoration(
            color:
                const Color(
              0xFFFFFEF7,
            ),
            borderRadius:
                BorderRadius
                    .circular(
              12,
            ),
            border:
                Border.all(
              color:
                  const Color(
                0xFF6B4F3A,
              ),
              width:
                  6,
            ),
            boxShadow: const [
              BoxShadow(
                color:
                    Colors.black26,
                blurRadius:
                    10,
              ),
            ],
          ),
          child:
              Column(
            children: [
              Text(
                scene.title
                    .toUpperCase(),
                textAlign:
                    TextAlign.center,
                style:
                    const TextStyle(
                  color:
                      Color(
                    0xFF173B63,
                  ),
                  fontWeight:
                      FontWeight
                          .bold,
                  fontSize:
                      14,
                ),
              ),

              const Divider(),

              Expanded(
                child:
                    Center(
                  child:
                      Text(
                    scene
                        .boardText,
                    textAlign:
                        TextAlign
                            .center,
                    style:
                        const TextStyle(
                      color:
                          Color(
                        0xFF202A35,
                      ),
                      fontSize:
                          13,
                      fontWeight:
                          FontWeight
                              .w500,
                    ),
                  ),
                ),
              ),

              SizedBox(
                height:
                    90,
                width:
                    double
                        .infinity,
                child:
                    AnimatedBuilder(
                  animation:
                      _diagramController,
                  builder:
                      (
                    context,
                    child,
                  ) {
                    return CustomPaint(
                      painter:
                          DynamicConceptPainter(
                        type:
                            scene
                                .diagram,
                        progress:
                            _diagramController
                                .value,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeacher() {
    return Positioned(
      right:
          2,
      bottom:
          3,
      child:
          AnimatedBuilder(
        animation:
            _teacherController,
        builder:
            (
          context,
          child,
        ) {
          return Transform
              .translate(
            offset:
                Offset(
              0,
              -_teacherController
                      .value *
                  6,
            ),
            child:
                child,
          );
        },
        child:
            SizedBox(
          width:
              105,
          height:
              205,
          child:
              CustomPaint(
            painter:
                FemaleTeacherPainter(),
          ),
        ),
      ),
    );
  }
}

class LessonScene {
  final String title;
  final String boardText;
  final String narration;
  final DiagramType diagram;

  LessonScene({
    required this.title,
    required this.boardText,
    required this.narration,
    required this.diagram,
  });
}

enum DiagramType {
  title,
  supportedBeam,
  oneLoad,
  twoLoads,
  reactions,
  deflection,
  general,
  summary,
}

class ClassroomPainter
    extends CustomPainter {
  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final wall =
        Paint()
          ..color =
              const Color(
            0xFFF1DFC4,
          );

    final floor =
        Paint()
          ..color =
              const Color(
            0xFF805B45,
          );

    canvas.drawRect(
      Offset.zero &
          size,
      wall,
    );

    canvas.drawRect(
      Rect.fromLTWH(
        0,
        size.height *
            0.82,
        size.width,
        size.height *
            0.18,
      ),
      floor,
    );

    final line =
        Paint()
          ..color =
              Colors.black12
          ..strokeWidth =
              1;

    for (
      double x = 0;
      x < size.width;
      x += 40
    ) {
      canvas.drawLine(
        Offset(
          x,
          size.height *
              0.82,
        ),
        Offset(
          x + 30,
          size.height,
        ),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant CustomPainter
        oldDelegate,
  ) {
    return false;
  }
}

class DynamicConceptPainter
    extends CustomPainter {
  final DiagramType type;
  final double progress;

  DynamicConceptPainter({
    required this.type,
    required this.progress,
  });

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final width =
        size.width;

    final height =
        size.height;

    final beamPaint =
        Paint()
          ..color =
              const Color(
            0xFF205B8E,
          )
          ..strokeWidth =
              7
          ..strokeCap =
              StrokeCap.round;

    final loadPaint =
        Paint()
          ..color =
              const Color(
            0xFFE53935,
          )
          ..strokeWidth =
              4
          ..strokeCap =
              StrokeCap.round;

    final reactionPaint =
        Paint()
          ..color =
              const Color(
            0xFF2E7D32,
          )
          ..strokeWidth =
              4
          ..strokeCap =
              StrokeCap.round;

    final textPainter =
        TextPainter(
      textDirection:
          TextDirection.ltr,
    );

    if (type ==
            DiagramType
                .title ||
        type ==
            DiagramType
                .summary) {
      return;
    }

    final left =
        25.0;

    final right =
        width - 25;

    final beamY =
        height * 0.56;

    canvas.drawLine(
      Offset(
        left,
        beamY,
      ),
      Offset(
        left +
            (right -
                    left) *
                progress,
        beamY,
      ),
      beamPaint,
    );

    if (type ==
            DiagramType
                .supportedBeam ||
        type ==
            DiagramType
                .oneLoad ||
        type ==
            DiagramType
                .twoLoads ||
        type ==
            DiagramType
                .reactions ||
        type ==
            DiagramType
                .deflection) {
      _drawSupport(
        canvas,
        Offset(
          left,
          beamY,
        ),
      );

      _drawSupport(
        canvas,
        Offset(
          right,
          beamY,
        ),
      );
    }

    if (type ==
            DiagramType
                .oneLoad ||
        type ==
            DiagramType
                .twoLoads ||
        type ==
            DiagramType
                .reactions ||
        type ==
            DiagramType
                .deflection) {
      _drawDownLoad(
        canvas,
        x:
            width *
                0.38,
        top:
            7,
        bottom:
            beamY -
                4,
        label:
            '10 kN',
        paint:
            loadPaint,
        textPainter:
            textPainter,
        progress:
            progress,
      );
    }

    if (type ==
            DiagramType
                .twoLoads ||
        type ==
            DiagramType
                .reactions ||
        type ==
            DiagramType
                .deflection) {
      _drawDownLoad(
        canvas,
        x:
            width *
                0.67,
        top:
            7,
        bottom:
            beamY -
                4,
        label:
            '20 kN',
        paint:
            loadPaint,
        textPainter:
            textPainter,
        progress:
            progress,
      );
    }

    if (type ==
        DiagramType.reactions) {
      _drawUpArrow(
        canvas,
        x:
            left +
                5,
        bottom:
            height -
                7,
        top:
            beamY +
                5,
        label:
            'R₁',
        paint:
            reactionPaint,
        textPainter:
            textPainter,
        progress:
            progress,
      );

      _drawUpArrow(
        canvas,
        x:
            right -
                5,
        bottom:
            height -
                7,
        top:
            beamY +
                5,
        label:
            'R₂',
        paint:
            reactionPaint,
        textPainter:
            textPainter,
        progress:
            progress,
      );
    }

    if (type ==
        DiagramType.deflection) {
      final path =
          Path();

      path.moveTo(
        left,
        beamY,
      );

      path.quadraticBezierTo(
        width / 2,
        beamY +
            25 *
                progress,
        right,
        beamY,
      );

      final deflection =
          Paint()
            ..color =
                const Color(
              0xFF8E24AA,
            )
            ..style =
                PaintingStyle
                    .stroke
            ..strokeWidth =
                4;

      canvas.drawPath(
        path,
        deflection,
      );
    }

    if (type ==
        DiagramType.general) {
      final circle =
          Paint()
            ..color =
                const Color(
              0xFF42A5F5,
            );

      canvas.drawCircle(
        Offset(
          width / 2,
          height / 2,
        ),
        20 *
            progress,
        circle,
      );
    }
  }

  void _drawSupport(
    Canvas canvas,
    Offset point,
  ) {
    final paint =
        Paint()
          ..color =
              const Color(
            0xFF37474F,
          )
          ..style =
              PaintingStyle
                  .fill;

    final path =
        Path()
          ..moveTo(
            point.dx -
                10,
            point.dy +
                18,
          )
          ..lineTo(
            point.dx +
                10,
            point.dy +
                18,
          )
          ..lineTo(
            point.dx,
            point.dy +
                2,
          )
          ..close();

    canvas.drawPath(
      path,
      paint,
    );
  }

  void _drawDownLoad(
    Canvas canvas, {
    required double x,
    required double top,
    required double bottom,
    required String label,
    required Paint paint,
    required TextPainter
        textPainter,
    required double progress,
  }) {
    final animatedBottom =
        top +
            (bottom -
                    top) *
                progress;

    canvas.drawLine(
      Offset(
        x,
        top,
      ),
      Offset(
        x,
        animatedBottom,
      ),
      paint,
    );

    if (progress >
        0.75) {
      canvas.drawLine(
        Offset(
          x,
          animatedBottom,
        ),
        Offset(
          x - 6,
          animatedBottom -
              9,
        ),
        paint,
      );

      canvas.drawLine(
        Offset(
          x,
          animatedBottom,
        ),
        Offset(
          x + 6,
          animatedBottom -
              9,
        ),
        paint,
      );

      textPainter.text =
          TextSpan(
        text:
            label,
        style:
            const TextStyle(
          color:
              Color(
            0xFFE53935,
          ),
          fontSize:
              11,
          fontWeight:
              FontWeight
                  .bold,
        ),
      );

      textPainter.layout();

      textPainter.paint(
        canvas,
        Offset(
          x -
              textPainter
                      .width /
                  2,
          0,
        ),
      );
    }
  }

  void _drawUpArrow(
    Canvas canvas, {
    required double x,
    required double bottom,
    required double top,
    required String label,
    required Paint paint,
    required TextPainter
        textPainter,
    required double progress,
  }) {
    final animatedTop =
        bottom -
            (bottom -
                    top) *
                progress;

    canvas.drawLine(
      Offset(
        x,
        bottom,
      ),
      Offset(
        x,
        animatedTop,
      ),
      paint,
    );

    if (progress >
        0.75) {
      canvas.drawLine(
        Offset(
          x,
          animatedTop,
        ),
        Offset(
          x - 6,
          animatedTop +
              9,
        ),
        paint,
      );

      canvas.drawLine(
        Offset(
          x,
          animatedTop,
        ),
        Offset(
          x + 6,
          animatedTop +
              9,
        ),
        paint,
      );

      textPainter.text =
          TextSpan(
        text:
            label,
        style:
            const TextStyle(
          color:
              Color(
            0xFF2E7D32,
          ),
          fontSize:
              11,
          fontWeight:
              FontWeight
                  .bold,
        ),
      );

      textPainter.layout();

      textPainter.paint(
        canvas,
        Offset(
          x -
              textPainter
                      .width /
                  2,
          bottom -
              12,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant DynamicConceptPainter
        oldDelegate,
  ) {
    return oldDelegate
                .progress !=
            progress ||
        oldDelegate.type !=
            type;
  }
}

class FemaleTeacherPainter
    extends CustomPainter {
  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final skin =
        Paint()
          ..color =
              const Color(
            0xFFD89B73,
          );

    final hair =
        Paint()
          ..color =
              const Color(
            0xFF24202A,
          );

    final dress =
        Paint()
          ..color =
              const Color(
            0xFF315FA8,
          );

    final black =
        Paint()
          ..color =
              Colors.black;

    canvas.drawCircle(
      const Offset(
        52,
        45,
      ),
      27,
      skin,
    );

    canvas.drawArc(
      Rect.fromLTWH(
        20,
        14,
        64,
        58,
      ),
      3.1,
      3.2,
      true,
      hair,
    );

    canvas.drawCircle(
      const Offset(
        42,
        44,
      ),
      3,
      black,
    );

    canvas.drawCircle(
      const Offset(
        62,
        44,
      ),
      3,
      black,
    );

    canvas.drawLine(
      const Offset(
        44,
        61,
      ),
      const Offset(
        60,
        61,
      ),
      Paint()
        ..color =
            Colors.red
        ..strokeWidth =
            2,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          24,
          72,
          58,
          82,
        ),
        const Radius.circular(
          16,
        ),
      ),
      dress,
    );

    final arm =
        Paint()
          ..color =
              skin.color
          ..strokeWidth =
              10
          ..strokeCap =
              StrokeCap.round;

    canvas.drawLine(
      const Offset(
        29,
        90,
      ),
      const Offset(
        4,
        68,
      ),
      arm,
    );

    canvas.drawLine(
      const Offset(
        76,
        90,
      ),
      const Offset(
        95,
        108,
      ),
      arm,
    );

    final leg =
        Paint()
          ..color =
              const Color(
            0xFF263238,
          )
          ..strokeWidth =
              12
          ..strokeCap =
              StrokeCap.round;

    canvas.drawLine(
      const Offset(
        40,
        151,
      ),
      const Offset(
        36,
        198,
      ),
      leg,
    );

    canvas.drawLine(
      const Offset(
        67,
        151,
      ),
      const Offset(
        71,
        198,
      ),
      leg,
    );
  }

  @override
  bool shouldRepaint(
    covariant CustomPainter
        oldDelegate,
  ) {
    return false;
  }
}
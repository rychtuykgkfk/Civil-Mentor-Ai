import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/widgets/animated_background.dart';
import '../../core/widgets/glass_card.dart';
import '../../service/groq_service.dart';

class AiScreen extends StatefulWidget {
  const AiScreen({super.key});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final TextEditingController _controller =
      TextEditingController();

  final List<Map<String, String>> messages = [];

  bool loading = false;
  bool chatLoaded = false;

  String selectedChapter = 'All TOS Chapters';

  final List<String> chapters = [
    'All TOS Chapters',
    'Slope and Deflection',
    'Fixed Beam',
    'Continuous Beam',
    'Moment Distribution Method',
    'Simple Trusses',
  ];

  static const String _chatStorageKey =
      'civil_mentor_ai_chat';

  static const String _chapterStorageKey =
      'civil_mentor_ai_selected_chapter';

  @override
  void initState() {
    super.initState();
    loadChat();
  }

  // ============================================================
  // LOAD SAVED CHAT
  // ============================================================

  Future<void> loadChat() async {
    try {
      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      final String? savedChat =
          prefs.getString(_chatStorageKey);

      final String? savedChapter =
          prefs.getString(_chapterStorageKey);

      if (savedChat != null &&
          savedChat.isNotEmpty) {
        final dynamic decoded =
            jsonDecode(savedChat);

        if (decoded is List) {
          messages.clear();

          for (final item in decoded) {
            if (item is Map) {
              messages.add(
                Map<String, String>.from(
                  item.map(
                    (key, value) => MapEntry(
                      key.toString(),
                      value.toString(),
                    ),
                  ),
                ),
              );
            }
          }
        }
      }

      if (savedChapter != null &&
          chapters.contains(savedChapter)) {
        selectedChapter = savedChapter;
      }
    } catch (error) {
      debugPrint(
        'Error loading AI chat: $error',
      );
    }

    if (!mounted) return;

    setState(() {
      chatLoaded = true;
    });
  }

  // ============================================================
  // SAVE CHAT
  // ============================================================

  Future<void> saveChat() async {
    try {
      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      await prefs.setString(
        _chatStorageKey,
        jsonEncode(messages),
      );

      await prefs.setString(
        _chapterStorageKey,
        selectedChapter,
      );
    } catch (error) {
      debugPrint(
        'Error saving AI chat: $error',
      );
    }
  }

  // ============================================================
  // SEND MESSAGE TO GROQ
  // ============================================================

  Future<void> sendMessage({
    String? quickQuestion,
  }) async {
    final String question =
        quickQuestion ?? _controller.text.trim();

    if (question.isEmpty || loading) {
      return;
    }

    setState(() {
      messages.add({
        'role': 'user',
        'text': question,
      });

      loading = true;
    });

    _controller.clear();

    await saveChat();

    final String prompt = '''
You are Civil Mentor AI, an expert Theory of Structures tutor.

The student has selected this chapter:

$selectedChapter

Student's question:

$question

Answer according to the selected chapter and the
Theory of Structures syllabus.

Use simple English suitable for an MSBTE Diploma
Civil Engineering student.

For theory answers:

- Use proper headings and subheadings.
- Give a clear definition.
- Explain the concept step by step.
- Include important points.
- Include formulas where required.
- Keep the answer exam-oriented.

For numerical questions:

- Write Given Data.
- Write Required.
- Write Formula.
- Substitute values.
- Show calculations step by step.
- Give the final answer with correct units.

Do not provide unrelated information.
''';

    try {
      // IMPORTANT:
      // timeout MUST be attached to the Future.
      final String answer =
          await GroqService.ask(prompt).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          return '''
❌ AI request timed out.

The AI server did not respond within 30 seconds.

Please try again.
''';
        },
      );

      if (!mounted) return;

      setState(() {
        messages.add({
          'role': 'ai',
          'text': answer,
        });

        loading = false;
      });

      await saveChat();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        messages.add({
          'role': 'ai',
          'text': '''
❌ Unable to get an answer.

Please try again.

Error:
$error
''',
        });

        loading = false;
      });

      await saveChat();
    }
  }

  // ============================================================
  // CLEAR CHAT
  // ============================================================

  Future<void> clearChat() async {
    setState(() {
      messages.clear();
    });

    try {
      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      await prefs.remove(_chatStorageKey);
    } catch (error) {
      debugPrint(
        'Error clearing chat: $error',
      );
    }
  }

  // ============================================================
  // QUICK BUTTON
  // ============================================================

  Widget quickButton({
    required IconData icon,
    required String label,
    required String question,
  }) {
    return GestureDetector(
      onTap: loading
          ? null
          : () {
              sendMessage(
                quickQuestion: question,
              );
            },
      child: Container(
        margin: const EdgeInsets.only(
          right: 10,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(
            alpha: 0.10,
          ),
          borderRadius:
              BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withValues(
              alpha: 0.18,
            ),
          ),
        ),
        child: Row(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            Icon(
              icon,
              color:
                  Colors.lightBlueAccent,
              size: 18,
            ),
            const SizedBox(
              width: 7,
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight:
                    FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // CHAT MESSAGE BUBBLE
  // ============================================================

  Widget bubble(
    Map<String, String> msg,
  ) {
    final bool isUser =
        msg['role'] == 'user';

    return Align(
      alignment: isUser
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Padding(
        padding:
            const EdgeInsets.symmetric(
          vertical: 8,
        ),
        child: GlassCard(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(
              maxWidth: 340,
            ),
            child: isUser
                ? Text(
                    msg['text'] ?? '',
                    style:
                        const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  )
                : MarkdownBody(
                    data:
                        msg['text'] ?? '',
                    selectable: true,
                    styleSheet:
                        MarkdownStyleSheet(
                      p:
                          const TextStyle(
                        color:
                            Colors.white,
                        fontSize: 16,
                        height: 1.5,
                      ),
                      h1:
                          const TextStyle(
                        color:
                            Colors.white,
                        fontSize: 23,
                        fontWeight:
                            FontWeight.bold,
                      ),
                      h2:
                          const TextStyle(
                        color:
                            Colors
                                .lightBlueAccent,
                        fontSize: 19,
                        fontWeight:
                            FontWeight.bold,
                      ),
                      h3:
                          const TextStyle(
                        color:
                            Colors.white,
                        fontSize: 17,
                        fontWeight:
                            FontWeight.bold,
                      ),
                      strong:
                          const TextStyle(
                        color:
                            Colors
                                .lightBlueAccent,
                        fontWeight:
                            FontWeight.bold,
                      ),
                      listBullet:
                          const TextStyle(
                        color:
                            Colors.white,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          Colors.transparent,
      body: AnimatedBackground(
        child: SafeArea(
          child: !chatLoaded
              ? const Center(
                  child:
                      CircularProgressIndicator(
                    color:
                        Colors
                            .lightBlueAccent,
                  ),
                )
              : Column(
                  children: [
                    const SizedBox(
                      height: 12,
                    ),

                    // =================================================
                    // HEADER
                    // =================================================

                    Padding(
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 18,
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                              children: [
                                Text(
                                  '🤖 Civil Mentor AI',
                                  style:
                                      TextStyle(
                                    color:
                                        Colors
                                            .white,
                                    fontSize:
                                        26,
                                    fontWeight:
                                        FontWeight
                                            .bold,
                                  ),
                                ),
                                SizedBox(
                                  height: 4,
                                ),
                                Text(
                                  'Your Theory of Structures tutor',
                                  style:
                                      TextStyle(
                                    color:
                                        Colors
                                            .white70,
                                    fontSize:
                                        14,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          IconButton(
                            onPressed:
                                messages
                                        .isEmpty ||
                                    loading
                                    ? null
                                    : clearChat,
                            icon:
                                const Icon(
                              Icons
                                  .delete_outline,
                              color:
                                  Colors.white,
                            ),
                            tooltip:
                                'Clear chat',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    // =================================================
                    // CHAPTER SELECTOR
                    // =================================================

                    Padding(
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 16,
                      ),
                      child: GlassCard(
                        padding:
                            const EdgeInsets
                                .symmetric(
                          horizontal: 18,
                          vertical: 4,
                        ),
                        child:
                            DropdownButtonHideUnderline(
                          child:
                              DropdownButton<
                                  String>(
                            value:
                                selectedChapter,
                            isExpanded:
                                true,
                            dropdownColor:
                                const Color(
                              0xFF16213E,
                            ),
                            icon:
                                const Icon(
                              Icons
                                  .keyboard_arrow_down,
                              color:
                                  Colors.white,
                            ),
                            style:
                                const TextStyle(
                              color:
                                  Colors.white,
                              fontSize: 16,
                            ),
                            items: chapters
                                .map(
                              (
                                chapter,
                              ) {
                                return DropdownMenuItem<
                                    String>(
                                  value:
                                      chapter,
                                  child:
                                      Text(
                                    chapter,
                                    style:
                                        const TextStyle(
                                      color:
                                          Colors
                                              .white,
                                    ),
                                  ),
                                );
                              },
                            ).toList(),
                            onChanged:
                                loading
                                    ? null
                                    : (
                                        value,
                                      ) async {
                                        if (value ==
                                            null) {
                                          return;
                                        }

                                        setState(
                                          () {
                                            selectedChapter =
                                                value;
                                          },
                                        );

                                        await saveChat();
                                      },
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    // =================================================
                    // QUICK BUTTONS
                    // =================================================

                    SizedBox(
                      height: 48,
                      child: ListView(
                        padding:
                            const EdgeInsets
                                .symmetric(
                          horizontal: 16,
                        ),
                        scrollDirection:
                            Axis.horizontal,
                        children: [
                          quickButton(
                            icon: Icons
                                .menu_book,
                            label:
                                'Explain',
                            question:
                                'Explain the important concepts of $selectedChapter in simple language.',
                          ),

                          quickButton(
                            icon: Icons
                                .calculate,
                            label:
                                'Numerical',
                            question:
                                'Give one important solved numerical from $selectedChapter. Show all steps, formulas and units.',
                          ),

                          quickButton(
                            icon: Icons
                                .assignment,
                            label:
                                'Important Qs',
                            question:
                                'Give important exam questions from $selectedChapter. Include short-answer and long-answer questions.',
                          ),

                          quickButton(
                            icon:
                                Icons.quiz,
                            label:
                                'MCQs',
                            question:
                                'Generate 10 important MCQs from $selectedChapter. Give four options, correct answer and a short explanation.',
                          ),

                          quickButton(
                            icon: Icons
                                .record_voice_over,
                            label:
                                'Viva',
                            question:
                                'Generate 10 viva questions and short answers from $selectedChapter.',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 5,
                    ),

                    // =================================================
                    // CHAT AREA
                    // =================================================

                    Expanded(
                      child:
                          messages.isEmpty
                              ? const Center(
                                  child:
                                      Padding(
                                    padding:
                                        EdgeInsets
                                            .all(
                                      30,
                                    ),
                                    child:
                                        Column(
                                      mainAxisSize:
                                          MainAxisSize
                                              .min,
                                      children: [
                                        Icon(
                                          Icons
                                              .school_outlined,
                                          color:
                                              Colors
                                                  .lightBlueAccent,
                                          size:
                                              70,
                                        ),
                                        SizedBox(
                                          height:
                                              18,
                                        ),
                                        Text(
                                          'Ask a Theory of Structures question',
                                          textAlign:
                                              TextAlign
                                                  .center,
                                          style:
                                              TextStyle(
                                            color:
                                                Colors
                                                    .white,
                                            fontSize:
                                                19,
                                            fontWeight:
                                                FontWeight
                                                    .w600,
                                          ),
                                        ),
                                        SizedBox(
                                          height:
                                              8,
                                        ),
                                        Text(
                                          'Your chat will be saved automatically',
                                          textAlign:
                                              TextAlign
                                                  .center,
                                          style:
                                              TextStyle(
                                            color:
                                                Colors
                                                    .white60,
                                            fontSize:
                                                14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : ListView
                                  .builder(
                                  padding:
                                      const EdgeInsets
                                          .all(
                                    16,
                                  ),
                                  itemCount:
                                      messages.length +
                                          (loading
                                              ? 1
                                              : 0),
                                  itemBuilder:
                                      (
                                    context,
                                    index,
                                  ) {
                                    if (loading &&
                                        index ==
                                            messages
                                                .length) {
                                      return const Padding(
                                        padding:
                                            EdgeInsets
                                                .all(
                                          20,
                                        ),
                                        child:
                                            Center(
                                          child:
                                              CircularProgressIndicator(
                                            color:
                                                Colors
                                                    .lightBlueAccent,
                                          ),
                                        ),
                                      );
                                    }

                                    return bubble(
                                      messages[
                                          index],
                                    );
                                  },
                                ),
                    ),

                    // =================================================
                    // INPUT AREA
                    // =================================================

                    Padding(
                      padding:
                          const EdgeInsets
                              .fromLTRB(
                        16,
                        8,
                        16,
                        16,
                      ),
                      child: Row(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .end,
                        children: [
                          Expanded(
                            child:
                                GlassCard(
                              padding:
                                  const EdgeInsets
                                      .symmetric(
                                horizontal:
                                    16,
                                vertical:
                                    4,
                              ),
                              child:
                                  TextField(
                                controller:
                                    _controller,
                                enabled:
                                    !loading,
                                minLines:
                                    1,
                                maxLines:
                                    4,
                                style:
                                    const TextStyle(
                                  color:
                                      Colors
                                          .white,
                                  fontSize:
                                      16,
                                ),
                                textInputAction:
                                    TextInputAction
                                        .send,
                                onSubmitted:
                                    (
                                  _,
                                ) {
                                  sendMessage();
                                },
                                decoration:
                                    const InputDecoration(
                                  border:
                                      InputBorder
                                          .none,
                                  hintText:
                                      'Ask about the selected chapter...',
                                  hintStyle:
                                      TextStyle(
                                    color:
                                        Colors
                                            .white54,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(
                            width: 12,
                          ),

                          FloatingActionButton(
                            backgroundColor:
                                Colors.blue,
                            onPressed:
                                loading
                                    ? null
                                    : () {
                                        sendMessage();
                                      },
                            child:
                                loading
                                    ? const SizedBox(
                                        height:
                                            24,
                                        width:
                                            24,
                                        child:
                                            CircularProgressIndicator(
                                          strokeWidth:
                                              2,
                                          color:
                                              Colors
                                                  .white,
                                        ),
                                      )
                                    : const Icon(
                                        Icons
                                            .send,
                                        color:
                                            Colors
                                                .white,
                                      ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
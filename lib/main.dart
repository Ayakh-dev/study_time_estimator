import 'package:flutter/material.dart';

void main() {
  runApp(const StudyTimeEstimatorApp());
}

class StudyTimeEstimatorApp extends StatelessWidget {
  const StudyTimeEstimatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Time Estimator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6200EE),
        ),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const StudyHomeScreen(),
    );
  }
}

class StudyHomeScreen extends StatefulWidget {
  const StudyHomeScreen({super.key});

  @override
  State<StudyHomeScreen> createState() => _StudyHomeScreenState();
}

class _StudyHomeScreenState extends State<StudyHomeScreen> {
  // controllers for the textfields
  final _courseController = TextEditingController();
  final _chaptersController = TextEditingController();
  final _minutesController = TextEditingController();

  // easy | medium | hard
  String _difficulty = 'easy';

  // result text shown at the bottom
  String _resultText = 'No plan calculated yet.';

  @override
  void dispose() {
    _courseController.dispose();
    _chaptersController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  void _calculatePlan() {
    final course = _courseController.text.trim();
    final chaptersStr = _chaptersController.text.trim();
    final minutesStr = _minutesController.text.trim();

    // basic validation
    if (course.isEmpty) {
      _showSnack('Please enter course name');
      return;
    }
    if (chaptersStr.isEmpty) {
      _showSnack('Please enter number of chapters');
      return;
    }
    if (minutesStr.isEmpty) {
      _showSnack('Please enter minutes per day');
      return;
    }

    final chapters = int.tryParse(chaptersStr);
    final minutesPerDay = int.tryParse(minutesStr);

    if (chapters == null || chapters <= 0) {
      _showSnack('Chapters must be a positive number');
      return;
    }
    if (minutesPerDay == null || minutesPerDay <= 0) {
      _showSnack('Minutes per day must be a positive number');
      return;
    }

    // difficulty multiplier
    double multiplier;
    switch (_difficulty) {
      case 'medium':
        multiplier = 1.3;
        break;
      case 'hard':
        multiplier = 1.6;
        break;
      case 'easy':
      default:
        multiplier = 1.0;
    }

    // formula
    const int basePerChapter = 45; // minutes
    final double totalMinutes = chapters * basePerChapter * multiplier;
    final int daysNeeded = (totalMinutes / minutesPerDay).ceil();

    final result = StringBuffer()
      ..writeln('Course: $course')
      ..writeln('Chapters: $chapters')
      ..writeln('Difficulty: ${_difficultyLabel()}')
      ..writeln()
      ..writeln('→ Study $minutesPerDay minutes/day')
      ..writeln('→ For about $daysNeeded day(s)')
      ..writeln('Total estimated minutes: ${totalMinutes.toInt()} min');

    setState(() {
      _resultText = result.toString();
    });
  }

  String _difficultyLabel() {
    switch (_difficulty) {
      case 'medium':
        return 'Medium';
      case 'hard':
        return 'Hard';
      case 'easy':
      default:
        return 'Easy';
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        title: const Text('Study Time Estimator'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ───────────── INPUT CARD ─────────────
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Course Info',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _courseController,
                      decoration: const InputDecoration(
                        labelText: 'Course name',
                        hintText: 'e.g. Mobile App Development',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _chaptersController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Number of chapters',
                        hintText: 'e.g. 8',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Difficulty',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      children: [
                        ChoiceChip(
                          label: const Text('Easy'),
                          selected: _difficulty == 'easy',
                          onSelected: (_) {
                            setState(() => _difficulty = 'easy');
                          },
                        ),
                        ChoiceChip(
                          label: const Text('Medium'),
                          selected: _difficulty == 'medium',
                          onSelected: (_) {
                            setState(() => _difficulty = 'medium');
                          },
                        ),
                        ChoiceChip(
                          label: const Text('Hard'),
                          selected: _difficulty == 'hard',
                          onSelected: (_) {
                            setState(() => _difficulty = 'hard');
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _minutesController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Minutes per day',
                        hintText: 'e.g. 60',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _calculatePlan,
                      child: const Text('Calculate plan'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ───────────── RESULT CARD ─────────────
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _resultText,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ───────────── FOOTER ─────────────
            const Text(
              'Made for CSCI410 – Single screen, no database.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'quiz_result_screen.dart';

class _QuizQuestion {
  const _QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
}

class _CivicActivity {
  const _CivicActivity({
    required this.title,
    required this.subtitle,
    required this.points,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final int points;
  final IconData icon;
}

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  final Set<int> _completedActivities = <int>{};
  final List<QuizAnswerRecord> _answerRecords = <QuizAnswerRecord>[];
  int _quizIndex = 0;
  int? _selectedOption;
  int _quizScore = 0;
  bool _quizFinished = false;

  static const List<_QuizQuestion> _questions = <_QuizQuestion>[
    _QuizQuestion(
      question:
          'Which document is commonly required for income-based subsidies?',
      options: <String>[
        'Income Certificate',
        'Driving License',
        'Library Card',
        'Club Membership ID',
      ],
      correctIndex: 0,
    ),
    _QuizQuestion(
      question:
          'Where should citizens verify official government scheme rules?',
      options: <String>[
        'Random social media posts',
        'Official .gov.in / department portals',
        'Unverified chain messages',
        'Anonymous online forums',
      ],
      correctIndex: 1,
    ),
    _QuizQuestion(
      question: 'What is the main benefit of digital public service portals?',
      options: <String>[
        'Longer physical queues',
        'More paperwork',
        'Transparent online application tracking',
        'Higher processing fees',
      ],
      correctIndex: 2,
    ),
    _QuizQuestion(
      question:
          'Which category covers scholarships and tuition stipends for students?',
      options: <String>[
        'Agriculture',
        'Housing',
        'Employment',
        'Education',
      ],
      correctIndex: 3,
    ),
  ];

  static const List<_CivicActivity> _activities = <_CivicActivity>[
    _CivicActivity(
      title: 'Digital Literacy Pledge',
      subtitle: 'Help a family member or neighbor use an online citizen portal.',
      points: 20,
      icon: Icons.devices_outlined,
    ),
    _CivicActivity(
      title: 'Share a Verified Scheme Guide',
      subtitle: 'Inform someone eligible about a healthcare or education scheme.',
      points: 15,
      icon: Icons.share_outlined,
    ),
    _CivicActivity(
      title: 'Local Cleanliness & Safety Check',
      subtitle: 'Participate in a neighborhood cleanliness or safety awareness drive.',
      points: 25,
      icon: Icons.eco_outlined,
    ),
    _CivicActivity(
      title: 'Document Readiness Checklist',
      subtitle: 'Organize digital copies of key ID and residency certificates.',
      points: 10,
      icon: Icons.folder_copy_outlined,
    ),
  ];

  int get _activityPoints {
    int total = 0;
    for (final int index in _completedActivities) {
      total += _activities[index].points;
    }
    return total;
  }

  void _answerQuestion(int index) {
    if (_selectedOption != null) {
      return;
    }
    final _QuizQuestion q = _questions[_quizIndex];
    final bool isCorrect = index == q.correctIndex;
    setState(() {
      _selectedOption = index;
      if (isCorrect) {
        _quizScore++;
      }
      _answerRecords.add(
        QuizAnswerRecord(
          question: q.question,
          selectedAnswer: q.options[index],
          correctAnswer: q.options[q.correctIndex],
          isCorrect: isCorrect,
        ),
      );
    });
  }

  void _nextQuestion() {
    if (_quizIndex + 1 < _questions.length) {
      setState(() {
        _quizIndex++;
        _selectedOption = null;
      });
    } else {
      setState(() => _quizFinished = true);
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => QuizResultScreen(
            records: List<QuizAnswerRecord>.unmodifiable(_answerRecords),
            onRetake: _restartQuiz,
          ),
        ),
      );
    }
  }

  void _restartQuiz() {
    setState(() {
      _quizIndex = 0;
      _selectedOption = null;
      _quizScore = 0;
      _quizFinished = false;
      _answerRecords.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final int totalPoints = _activityPoints + (_quizScore * 10);

    return Scaffold(
      appBar: AppBar(title: const Text('Activities')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[AppColors.primaryDark, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'CIVIC AWARENESS SCORE',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Colors.white70,
                              letterSpacing: 1.1,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$totalPoints Points',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Complete quizzes and public service pledges to earn points.',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.emoji_events_outlined,
                  size: 44,
                  color: Colors.white,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Awareness Quiz',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _quizFinished
                  ? Column(
                      children: <Widget>[
                        const Icon(
                          Icons.verified_rounded,
                          size: 44,
                          color: AppColors.success,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Quiz Completed! $_quizScore / ${_questions.length}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'You earned ${_quizScore * 10} awareness points.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: _restartQuiz,
                          child: const Text('Retake Quiz'),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Question ${_quizIndex + 1} of ${_questions.length}',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _questions[_quizIndex].question,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        for (int i = 0;
                            i < _questions[_quizIndex].options.length;
                            i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: OutlinedButton(
                              onPressed: () => _answerQuestion(i),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(44),
                                alignment: Alignment.centerLeft,
                                side: BorderSide(
                                  color: _selectedOption == null
                                      ? AppColors.lightBorder
                                      : i == _questions[_quizIndex].correctIndex
                                          ? AppColors.success
                                          : i == _selectedOption
                                              ? AppColors.danger
                                              : AppColors.lightBorder,
                                  width: _selectedOption != null &&
                                          (i ==
                                                  _questions[_quizIndex]
                                                      .correctIndex ||
                                              i == _selectedOption)
                                      ? 1.5
                                      : 1,
                                ),
                              ),
                              child: Text(_questions[_quizIndex].options[i]),
                            ),
                          ),
                        if (_selectedOption != null)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: _nextQuestion,
                              icon: const Icon(Icons.arrow_forward_rounded),
                              label: Text(
                                _quizIndex + 1 < _questions.length
                                    ? 'Next Question'
                                    : 'Finish Quiz',
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Public Service Pledges',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < _activities.length; i++)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: CheckboxListTile(
                value: _completedActivities.contains(i),
                onChanged: (bool? checked) {
                  setState(() {
                    if (checked ?? false) {
                      _completedActivities.add(i);
                    } else {
                      _completedActivities.remove(i);
                    }
                  });
                },
                secondary: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_activities[i].icon, color: AppColors.primary),
                ),
                title: Text(
                  _activities[i].title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(
                  '${_activities[i].subtitle} (+${_activities[i].points} pts)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

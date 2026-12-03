import 'package:my_first_app/features/learn/expedition_progress.dart';
import 'package:flutter/material.dart';
import 'package:my_first_app/app/theme/app_theme.dart';
import 'package:my_first_app/data/app_store.dart';
import 'package:my_first_app/data/models/models.dart';
import 'package:my_first_app/services/ai_guide_service.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

/// Реальные обучающие ролики про выживание в лесу.
const survivalVideos = <Map<String, String>>[
  {
    'title': 'МЧС России: как не заблудиться в лесу',
    'id': '1-8q7slcvBM',
  },
  {
    'title': 'МЧС России: если заблудился в лесу',
    'id': 'BxTdVsjhWpk',
  },
  {
    'title': 'Безопасность при грозе · NWS, на английском',
    'id': 'p4V1eFa1vxw',
  },
];

class CourseDetailScreen extends StatelessWidget {
  final Map<String, dynamic> category;

  const CourseDetailScreen({super.key, required this.category});

  void _openVideo(BuildContext context, String videoId, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => CourseVideoScreen(videoId: videoId, title: title)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(category['title'])),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (AppStore().hashtagKeyForCourse('${category['title']}') ==
                'survival') ...[
              GestureDetector(
                onTap: () => _openVideo(context, survivalVideos.first['id']!,
                    survivalVideos.first['title']!),
                child: Container(
                  height: 220,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                        colors: [Color(0xFF102A20), Color(0xFF1B5E3B)]),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: Colors.black.withValues(alpha: 0.15),
                          ),
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                shape: BoxShape.circle),
                            child: const Icon(Icons.play_arrow_rounded,
                                size: 48, color: Colors.white),
                          ),
                          const SizedBox(height: 10),
                          const Text('Обучающее видео',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(survivalVideos.first['title']!,
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Ещё ролики',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...survivalVideos.skip(1).map((v) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.ondemand_video,
                          color: AppColors.forestMid),
                      title: Text(v['title']!),
                      trailing: const Icon(Icons.play_circle_outline),
                      onTap: () => _openVideo(context, v['id']!, v['title']!),
                    ),
                  )),
            ],
            const SizedBox(height: 20),
            const Text('О курсе',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(category['description'],
                style: TextStyle(fontSize: 15, color: Colors.grey.shade700)),
            const SizedBox(height: 12),
            if (category['title'].toString().contains('заблудился'))
              ExpansionTile(
                  title: const Text('Источники и подготовка'),
                  children: [
                    const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                            '16 ситуационных вопросов; в попытке — 8 случайных. После прохождения разберите ошибки. Курс помогает подготовиться, но не заменяет практические занятия.')),
                    for (final source in const <(String, String)>[
                      (
                        'МЧС: если потерялся в лесу',
                        'https://32.mchs.gov.ru/rekomendacii-naseleniyu/esli-poteryalsya-v-lesu'
                      ),
                      (
                        'NPS: базовое снаряжение',
                        'https://www.nps.gov/articles/10essentials.htm'
                      ),
                      (
                        'NWS: безопасность во время грозы',
                        'https://www.weather.gov/safety/lightning-outdoors'
                      ),
                    ])
                      ListTile(
                          title: Text(source.$1),
                          trailing: const Icon(Icons.open_in_new),
                          onTap: () async {
                            try {
                              final opened = await launchUrl(
                                  Uri.parse(source.$2),
                                  mode: LaunchMode.externalApplication);
                              if (!opened) throw StateError('link');
                            } catch (_) {
                              if (context.mounted)
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Не удалось открыть источник')));
                            }
                          }),
                  ]),
            Text('Пройдите тест. Для успешной сдачи нужно ≥80%.',
                style: TextStyle(fontSize: 14, color: Colors.grey[600])),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  final title = category['title'] as String;
                  final questions = AiGuideService().questionsForCourse(title);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => QuizScreen(
                            questions: questions, courseTitle: title)),
                  );
                },
                icon: const Icon(Icons.quiz),
                label: const Text('Пройти тест'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: category['color'],
                    foregroundColor: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CourseVideoScreen extends StatefulWidget {
  final String videoId;
  final String title;
  const CourseVideoScreen(
      {super.key, required this.videoId, required this.title});

  @override
  State<CourseVideoScreen> createState() => _CourseVideoScreenState();
}

class _CourseVideoScreenState extends State<CourseVideoScreen> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(showFullscreenButton: true),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        children: [
          YoutubePlayer(controller: _controller, aspectRatio: 16 / 9),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Совет: после ролика пройдите тест курса.'),
          ),
        ],
      ),
    );
  }
}

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  final List<Map<String, dynamic>> _categories = const [
    {
      'title': '🎣 Дикая рыбалка',
      'description': 'Как поймать рыбу в дикой природе',
      'icon': '🎣',
      'color': Colors.blue,
    },
    {
      'title': '🌿 Опасные растения',
      'description': 'Как распознать борщевик и другие опасные растения',
      'icon': '🌿',
      'color': Colors.red,
    },
    {
      'title': '🌍 Экологическая безопасность',
      'description': 'Как вести себя в природе и защищать экологию',
      'icon': '🌍',
      'color': Colors.green,
    },
    {
      'title': '🧭 Что делать если заблудился',
      'description': 'Правила выживания в лесу',
      'icon': '🧭',
      'color': Colors.orange,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Паспорт исследователя'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _categories.length + 1,
        itemBuilder: (_, i) {
          if (i == 0) {
            return const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: ExpeditionProgress(),
            );
          }
          final category = _categories[i - 1];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CourseDetailScreen(category: category),
                ),
              ),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color:
                            (category['color'] as Color).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(category['icon'],
                          style: const TextStyle(fontSize: 28)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category['title'],
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            category['description'],
                            style: TextStyle(
                                fontSize: 13, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios,
                        color: Colors.grey[400], size: 16),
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

// 📖 ЭКРАН ДЕТАЛЕЙ КУРСА
// 📝 ЭКРАН ТЕСТА
class QuizScreen extends StatefulWidget {
  final List<Question> questions;
  final String courseTitle;

  const QuizScreen({
    super.key,
    required this.questions,
    required this.courseTitle,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<Question> _shuffledQuestions;
  int _currentQuestionIndex = 0;
  final Map<int, int> _userAnswers = {}; // questionIndex -> selectedOptionIndex
  bool _showResult = false;
  bool _savingResult = false;

  @override
  void initState() {
    super.initState();
    _shuffledQuestions = _shuffleQuestions();
  }

  List<Question> _shuffleQuestions() => [
        for (final question in widget.questions) _shuffleOptions(question),
      ]..shuffle();

  Question _shuffleOptions(Question question) {
    final order = List.generate(question.options.length, (index) => index)
      ..shuffle();
    return Question(
      questionText: question.questionText,
      options: [for (final index in order) question.options[index]],
      correctOptionIndex: order.indexOf(question.correctOptionIndex),
      explanation: question.explanation,
    );
  }

  void _selectAnswer(int optionIndex) {
    if (_userAnswers.containsKey(_currentQuestionIndex)) return;

    setState(() {
      _userAnswers[_currentQuestionIndex] = optionIndex;
    });
  }

  Future<void> _nextQuestion() async {
    if (_currentQuestionIndex < _shuffledQuestions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    } else {
      final correctCount = _userAnswers.entries
          .where((e) => e.value == _shuffledQuestions[e.key].correctOptionIndex)
          .length;
      setState(() => _savingResult = true);
      try {
        await AppStore().saveTestResult(
          widget.courseTitle,
          correctCount,
          _shuffledQuestions.length,
        );
        if (mounted) setState(() => _showResult = true);
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Не удалось сохранить результат. Попробуйте снова.'),
          ));
        }
      } finally {
        if (mounted) setState(() => _savingResult = false);
      }
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

  double _calculateScore() {
    int correctAnswers = 0;
    _userAnswers.forEach((questionIndex, selectedOption) {
      if (selectedOption ==
          _shuffledQuestions[questionIndex].correctOptionIndex) {
        correctAnswers++;
      }
    });
    return correctAnswers / _shuffledQuestions.length;
  }

  @override
  Widget build(BuildContext context) {
    if (_showResult) {
      return _buildResultScreen();
    }

    final currentQuestion = _shuffledQuestions[_currentQuestionIndex];
    final hasAnswered = _userAnswers.containsKey(_currentQuestionIndex);
    final selectedOption = _userAnswers[_currentQuestionIndex];
    final isCorrect = selectedOption == currentQuestion.correctOptionIndex;

    return Scaffold(
      appBar: AppBar(
        title: Text('Тест: ${widget.courseTitle}'),
      ),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(
                  Theme.of(context).colorScheme.surface,
                  Theme.of(context).colorScheme.primaryContainer,
                  (_currentQuestionIndex + 1) / _shuffledQuestions.length)!,
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: Column(
          children: [
            // Прогресс-бар
            LinearProgressIndicator(
              value: (_currentQuestionIndex + 1) / _shuffledQuestions.length,
              backgroundColor: Colors.grey[200],
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Вопрос ${_currentQuestionIndex + 1} из ${_shuffledQuestions.length}',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Текст вопроса
                    Text(
                      currentQuestion.questionText,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 24),

                    // Варианты ответов
                    ...List.generate(currentQuestion.options.length, (index) {
                      final isSelected = selectedOption == index;
                      final isCorrectAnswer =
                          index == currentQuestion.correctOptionIndex;
                      final showCorrectness = hasAnswered;

                      Color? backgroundColor;
                      if (showCorrectness) {
                        if (isCorrectAnswer) {
                          backgroundColor = Colors.green[100];
                        } else if (isSelected && !isCorrectAnswer) {
                          backgroundColor = Colors.red[100];
                        }
                      } else if (isSelected) {
                        backgroundColor = Colors.blue[100];
                      }

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ElevatedButton(
                          onPressed:
                              hasAnswered ? null : () => _selectAnswer(index),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: backgroundColor ?? Colors.white,
                            foregroundColor: Colors.black,
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.all(16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: isSelected
                                    ? Colors.blue
                                    : Colors.grey[300]!,
                                width: 2,
                              ),
                            ),
                          ),
                          child: Text(
                            '${String.fromCharCode(65 + index)}. ${currentQuestion.options[index]}',
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                      );
                    }),

                    // Объяснение (показывается после ответа)
                    if (hasAnswered) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color:
                              isCorrect ? Colors.green[50] : Colors.orange[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isCorrect ? Colors.green : Colors.orange,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  isCorrect ? Icons.check_circle : Icons.info,
                                  color:
                                      isCorrect ? Colors.green : Colors.orange,
                                  size: 24,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isCorrect ? 'Правильно!' : 'Объяснение:',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isCorrect
                                        ? Colors.green[800]
                                        : Colors.orange[800],
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              currentQuestion.explanation,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Кнопки навигации
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)
                ],
              ),
              child: Row(
                children: [
                  if (_currentQuestionIndex > 0)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _savingResult ? null : _previousQuestion,
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Назад'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  if (_currentQuestionIndex > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed:
                          hasAnswered && !_savingResult ? _nextQuestion : null,
                      icon: Icon(
                          _currentQuestionIndex < _shuffledQuestions.length - 1
                              ? Icons.arrow_forward
                              : Icons.check),
                      label: Text(
                          _currentQuestionIndex < _shuffledQuestions.length - 1
                              ? 'Далее'
                              : 'Завершить тест'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultScreen() {
    final score = _calculateScore();
    final passed = score >= 0.8;
    final percent = (score * 100).round();
    final total = _shuffledQuestions.length;
    final correct = (score * total).round();
    final tagKey = AppStore().hashtagKeyForCourse(widget.courseTitle);
    final tag = availableHashtags[tagKey]?.tag;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Результаты испытания')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                decoration: BoxDecoration(
                  color: passed
                      ? colors.primaryContainer
                      : colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(passed ? Icons.verified : Icons.explore_outlined,
                        size: 44, color: colors.primary),
                    const SizedBox(height: 8),
                    Text(passed ? 'Испытание пройдено' : 'Попробуйте ещё раз',
                        style: Theme.of(context).textTheme.headlineSmall),
                    Text('$correct из $total · $percent%'),
                    const SizedBox(height: 6),
                    if (passed && tag != null)
                      Chip(label: Text(tag))
                    else
                      const Text('Для штампа нужно набрать минимум 80%.'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const ExpeditionProgress(insideResult: true),
              if (!passed || correct < total) ...[
                const SizedBox(height: 20),
                Text('Разбор ошибок',
                    style: Theme.of(context).textTheme.titleLarge),
                for (var index = 0; index < total; index++)
                  if (_userAnswers[index] !=
                      _shuffledQuestions[index].correctOptionIndex)
                    ExpansionTile(
                      title: Text(_shuffledQuestions[index].questionText),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      children: [
                        Text(_shuffledQuestions[index].options[
                            _shuffledQuestions[index].correctOptionIndex]),
                        Text(_shuffledQuestions[index].explanation),
                      ],
                    ),
              ],
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.check),
                label: const Text('Закончить'),
              ),
              OutlinedButton.icon(
                onPressed: () => setState(() {
                  _shuffledQuestions = _shuffleQuestions();
                  _currentQuestionIndex = 0;
                  _userAnswers.clear();
                  _showResult = false;
                }),
                icon: const Icon(Icons.refresh),
                label: const Text('Пройти заново'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

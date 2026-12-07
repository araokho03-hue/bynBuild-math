import 'dart:async';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'state.dart';
import 'widgets.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  Timer? _timer;
  int _timeLeft = 15;
  int _maxTime = 15;
  bool _answered = false;
  int? _selected;
  List<int> _options = [];
  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(milliseconds: 600));
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadQuestion());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _confetti.dispose();
    super.dispose();
  }

  void _loadQuestion() {
    if (!mounted) return;
    final state = context.read<AppState>();
    if (state.currentQuestionIndex >= state.questions.length) {
      _finish();
      return;
    }
    setState(() {
      _answered = false;
      _selected = null;
      _maxTime = state.difficultyTime;
      _timeLeft = _maxTime;
      _options = _makeOptions(
          state.questions[state.currentQuestionIndex].answer);
    });
    _startTimer();
  }

  List<int> _makeOptions(int correct) {
    final set = <int>{correct};
    final rnd = Random();
    int guard = 0;
    while (set.length < 4 && guard < 100) {
      guard++;
      final offset = (1 + rnd.nextInt(5)) * (rnd.nextBool() ? 1 : -1);
      final w = correct + offset;
      if (w > 0 && w <= 100) set.add(w);
    }
    while (set.length < 4) {
      set.add(rnd.nextInt(100) + 1);
    }
    final list = set.toList()..shuffle(rnd);
    return list;
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _timeLeft--);
      if (_timeLeft <= 0) {
        t.cancel();
        _onTimeout();
      }
    });
  }

  void _onTimeout() {
    if (_answered) return;
    _answered = true;
    final state = context.read<AppState>();
    state.timeoutAnswer();
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.heavyImpact();
    setState(() {});
    Future.delayed(const Duration(milliseconds: 1400), _next);
  }

  void _onAnswer(int val) {
    if (_answered) return;
    _timer?.cancel();
    _answered = true;
    _selected = val;
    final state = context.read<AppState>();
    final q = state.questions[state.currentQuestionIndex];
    if (val == q.answer) {
      state.answerCorrect();
      SystemSound.play(SystemSoundType.click);
      HapticFeedback.mediumImpact();
      _confetti.play();
    } else {
      state.answerWrong();
      HapticFeedback.heavyImpact();
      SystemSound.play(SystemSoundType.alert);
    }
    setState(() {});
    Future.delayed(const Duration(milliseconds: 1300), _next);
  }

  void _next() {
    if (!mounted) return;
    context.read<AppState>().nextQuestion();
    _loadQuestion();
  }

  void _finish() {
    final state = context.read<AppState>();
    final acc = state.finishQuiz();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => ResultScreen(accuracy: acc)),
    );
  }

  Future<void> _confirmQuit() async {
    _timer?.cancel();
    final state = context.read<AppState>();
    final ok = await showConfirmDialog(
      context,
      state.t('quitQuizTitle'),
      state.t('quitQuizDesc'),
      state.t('yes'),
      state.t('cancel'),
    );
    if (ok) {
      if (mounted) Navigator.pop(context);
    } else {
      if (!_answered) _startTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (state.questions.isEmpty ||
        state.currentQuestionIndex >= state.questions.length) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final q = state.questions[state.currentQuestionIndex];
    final total = state.questions.length;
    final progress = (state.currentQuestionIndex + 1) / total;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GlassCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${state.t('question')} ${state.currentQuestionIndex + 1} / $total',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700),
                                      ),
                                      Text(
                                        '${state.t('score')}: ${state.userScore}',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w900,
                                            color: Color(0xFF6366F1)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(99),
                                    child: LinearProgressIndicator(
                                      minHeight: 8,
                                      value: progress,
                                      backgroundColor:
                                          Colors.grey.withOpacity(0.2),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                              Color(0xFF6366F1)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            _timerCircle(),
                          ],
                        ),
                        if (state.currentStreak >= 3) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '🔥 ${state.t('streak')}: ${state.currentStreak}',
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.orange),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 30),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF6366F1).withOpacity(0.12),
                          const Color(0xFF14B8A6).withOpacity(0.12),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                          color: const Color(0xFF6366F1).withOpacity(0.2)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          state.t('quizQuestionPrompt'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.6),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FittedBox(
                          child: Text(
                            '${q.a} × ${q.b} = ؟',
                            style: const TextStyle(
                                fontSize: 44, fontWeight: FontWeight.w900),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.6,
                    children: List.generate(_options.length, (i) {
                      final val = _options[i];
                      final isCorrect = val == q.answer;
                      final isSelected = _selected == val;
                      Color bg;
                      if (_answered && isCorrect) {
                        bg = Colors.green;
                      } else if (_answered && isSelected && !isCorrect) {
                        bg = Colors.red;
                      } else {
                        bg = [
                          const Color(0xFF6366F1),
                          const Color(0xFF9333EA),
                          const Color(0xFF14B8A6),
                          const Color(0xFFE11D48),
                        ][i];
                      }
                      return Material(
                        color: bg,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: _answered ? null : () => _onAnswer(val),
                          child: Center(
                            child: Text(
                              '$val',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: _confirmQuit,
                    icon: const Icon(Icons.exit_to_app, size: 16),
                    label: Text(state.t('quitQuizBtn')),
                    style:
                        TextButton.styleFrom(foregroundColor: Colors.grey),
                  ),
                ],
              ),
            ),
            ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              numberOfParticles: 30,
              maxBlastForce: 20,
              minBlastForce: 8,
              gravity: 0.4,
            ),
          ],
        ),
      ),
    );
  }

  Widget _timerCircle() {
    final ratio = _maxTime == 0 ? 0.0 : _timeLeft / _maxTime;
    final color = _timeLeft <= 3 ? Colors.red : const Color(0xFF6366F1);
    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: CircularProgressIndicator(
              value: ratio,
              strokeWidth: 5,
              backgroundColor: Colors.grey.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          Text(
            '$_timeLeft',
            style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

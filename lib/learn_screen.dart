import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';

import 'state.dart';
import 'widgets.dart';
import 'quiz_screen.dart';

class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  final FlutterTts _tts = FlutterTts();
  bool _speaking = false;

  Future<void> _speakTable(AppState state) async {
    if (_speaking) {
      await _tts.stop();
      setState(() => _speaking = false);
      return;
    }
    await _tts.setLanguage(state.language == 'ar' ? 'ar-SA' : 'en-US');
    await _tts.setSpeechRate(0.5);
    final buf = StringBuffer();
    if (state.language == 'ar') {
      buf.write('جدول الضرب للعدد ${state.currentTable}. ');
      for (int i = 1; i <= 10; i++) {
        buf.write(
            '${state.currentTable} ضرب $i يساوي ${state.currentTable * i}. ');
      }
    } else {
      buf.write('Multiplication table for ${state.currentTable}. ');
      for (int i = 1; i <= 10; i++) {
        buf.write(
            '${state.currentTable} times $i equals ${state.currentTable * i}. ');
      }
    }
    setState(() => _speaking = true);
    await _tts.speak(buf.toString());
    if (mounted) setState(() => _speaking = false);
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final n = state.currentTable;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_forward),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${state.t('table')} $n',
                                style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900),
                              ),
                              Text(
                                state.t('learnSubtitle'),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _speakTable(state),
                          icon: Icon(
                            _speaking ? Icons.stop : Icons.volume_up,
                            size: 18,
                          ),
                          label: Text(state.t('listenTableBtn')),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            state.startQuiz('$n');
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const QuizScreen()),
                            );
                          },
                          icon: const Icon(Icons.school, size: 18),
                          label: Text(state.t('testThisTableBtn')),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6366F1),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 10,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.5,
                ),
                itemBuilder: (_, i) {
                  return SizedBox(
                    height: 100,
                    child: FlipCardWidget(
                      num: n,
                      multiplier: i + 1,
                      tapHint: state.t('tapToReveal'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

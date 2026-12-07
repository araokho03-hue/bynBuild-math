import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'state.dart';
import 'widgets.dart';
import 'learn_screen.dart';
import 'quiz_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _tableGradients = [
    [Color(0xFFEF4444), Color(0xFFEC4899)],
    [Color(0xFFF97316), Color(0xFFF59E0B)],
    [Color(0xFFF59E0B), Color(0xFFEAB308)],
    [Color(0xFF10B981), Color(0xFF0D9488)],
    [Color(0xFF06B6D4), Color(0xFF2563EB)],
    [Color(0xFF2563EB), Color(0xFF4F46E5)],
    [Color(0xFF4F46E5), Color(0xFF9333EA)],
    [Color(0xFF9333EA), Color(0xFFDB2777)],
    [Color(0xFFDB2777), Color(0xFFE11D48)],
    [Color(0xFF14B8A6), Color(0xFF047857)],
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(context, state),
              const SizedBox(height: 16),
              _hero(context, state),
              const SizedBox(height: 16),
              _stats(context, state),
              const SizedBox(height: 20),
              Text(
                state.t('selectTablesTitle'),
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 2),
              Text(
                state.t('selectTablesHint'),
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.55),
                ),
              ),
              const SizedBox(height: 12),
              _tablesGrid(context, state),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, AppState state) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6366F1), Color(0xFF14B8A6)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
                child: Text('🚀', style: TextStyle(fontSize: 22))),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    state.t('appTitle'),
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w900),
                  ),
                ),
                Text(
                  state.t('appSubtitle'),
                  style: TextStyle(
                    fontSize: 10,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.55),
                  ),
                ),
              ],
            ),
          ),
          _iconBtn(
            icon: state.soundOn ? Icons.volume_up : Icons.volume_off,
            onTap: state.toggleSound,
          ),
          _iconBtn(
            icon: state.darkMode ? Icons.light_mode : Icons.dark_mode,
            onTap: state.toggleTheme,
          ),
          _iconBtn(
            icon: Icons.translate,
            text: state.language == 'ar' ? 'EN' : 'ع',
            onTap: state.toggleLanguage,
          ),
          _iconBtn(
            icon: Icons.workspace_premium,
            badge: state.newBadge,
            onTap: () => showBadgesDialog(context),
          ),
        ],
      ),
    );
  }

  Widget _iconBtn({
    IconData? icon,
    String? text,
    VoidCallback? onTap,
    bool badge = false,
  }) {
    final btn = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 38,
        height: 38,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: icon != null
              ? Icon(icon, size: 18)
              : Text(text ?? '',
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w900)),
        ),
      ),
    );
    if (badge) {
      return Badge(
        backgroundColor: Colors.red,
        smallSize: 8,
        child: btn,
      );
    }
    return btn;
  }

  Widget _hero(BuildContext context, AppState state) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      gradient: LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [
          const Color(0xFF6366F1).withOpacity(0.15),
          Colors.transparent,
          const Color(0xFF14B8A6).withOpacity(0.15),
        ],
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -20,
            bottom: -30,
            child: Text(
              '×',
              style: TextStyle(
                fontSize: 150,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF6366F1).withOpacity(0.12),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  state.t('heroBadge'),
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF6366F1)),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                state.t('heroTitle'),
                style: const TextStyle(
                    fontSize: 21, fontWeight: FontWeight.w900, height: 1.3),
              ),
              const SizedBox(height: 8),
              Text(
                state.t('heroDesc'),
                style: TextStyle(
                  fontSize: 13,
                  height: 1.6,
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      state.startQuiz('comprehensive');
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const QuizScreen()),
                      );
                    },
                    icon: const Icon(Icons.play_circle, size: 20),
                    label: Text(state.t('startComprehensiveBtn')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final ok = await showConfirmDialog(
                        context,
                        state.t('resetTitle'),
                        state.t('resetDesc'),
                        state.t('yes'),
                        state.t('cancel'),
                      );
                      if (ok) state.resetStats();
                    },
                    icon: const Icon(Icons.refresh, size: 16),
                    label: Text(state.t('resetStatsBtnText')),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stats(BuildContext context, AppState state) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bar_chart, color: Color(0xFF6366F1), size: 20),
              const SizedBox(width: 8),
              Text(state.t('statsTitle'),
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800)),
            ],
          ),
          const Divider(height: 20),
          _statRow('🏆', state.t('statBestScoreLabel'), '${state.bestScore}'),
          const SizedBox(height: 8),
          _statRow('🧪', state.t('statTestsTakenLabel'), '${state.testsTaken}'),
          const SizedBox(height: 8),
          _statRow('🎯', state.t('statAccuracyLabel'), '${state.accuracy}%',
              valueColor: Colors.green),
          const SizedBox(height: 14),
          Text(
            state.t('difficultyLabel'),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _diffBtn(state, 'easy'),
              const SizedBox(width: 6),
              _diffBtn(state, 'medium'),
              const SizedBox(width: 6),
              _diffBtn(state, 'hard'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statRow(String emoji, String label, String value,
      {Color? valueColor}) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(emoji, style: const TextStyle(fontSize: 16)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600)),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: valueColor ?? const Color(0xFF6366F1),
          ),
        ),
      ],
    );
  }

  Widget _diffBtn(AppState state, String key) {
    final active = state.difficulty == key;
    return Expanded(
      child: InkWell(
        onTap: () => state.setDifficulty(key),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? Colors.green.withOpacity(0.15)
                : Colors.grey.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? Colors.green : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Center(
            child: Text(
              state.t(key),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: active ? Colors.green.shade700 : null,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tablesGrid(BuildContext context, AppState state) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 10,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.15,
      ),
      itemBuilder: (context, i) {
        final n = i + 1;
        final grad = _tableGradients[i % _tableGradients.length];
        return InkWell(
          onTap: () {
            state.currentTable = n;
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LearnScreen()),
            );
          },
          borderRadius: BorderRadius.circular(22),
          child: GlassCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: grad),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      '$n',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                Text(
                  '${state.t('table')} $n',
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w900),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      state.t('learn'),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF6366F1),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

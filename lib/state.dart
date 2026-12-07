import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Question {
  final int a;
  final int b;
  final int answer;
  Question(this.a, this.b) : answer = a * b;
}

class BadgeInfo {
  final String id;
  final String icon;
  final String titleAr;
  final String titleEn;
  final String descAr;
  final String descEn;
  const BadgeInfo(
    this.id,
    this.icon,
    this.titleAr,
    this.titleEn,
    this.descAr,
    this.descEn,
  );
}

const List<BadgeInfo> kBadges = [
  BadgeInfo('first_quiz', '🐣', 'الخطوة الأولى', 'First Step',
      'أكملت أوّل اختبار رياضيات لك!', 'Completed your first math quiz!'),
  BadgeInfo('streak_5', '🔥', 'متألق ناري', 'On Fire',
      'أجبت 5 إجابات صحيحة متتالية!', '5 correct answers in a row!'),
  BadgeInfo('streak_10', '⚡', 'عبقري السرعة', 'Speed Genius',
      'أجبت 10 إجابات صحيحة متتالية!', '10 correct answers in a row!'),
  BadgeInfo('perfect_score', '👑', 'العلامة الكاملة', 'Perfect Score',
      'حصلت على نسبة 100% في الاختبار!', 'Scored 100% on a quiz!'),
  BadgeInfo('master_multiplier', '🧙‍♂️', 'خبير الضرب الأسطوري', 'Master Multiplier',
      'أكملت أكثر من 10 اختبارات بنجاح!', 'Completed over 10 quizzes successfully!'),
];

class AppState extends ChangeNotifier {
  bool darkMode = false;
  String language = 'ar';
  String difficulty = 'easy';
  bool soundOn = true;
  int currentTable = 1;
  bool newBadge = false;

  int bestScore = 0;
  int testsTaken = 0;
  int totalCorrect = 0;
  int totalAnswered = 0;
  List<String> unlockedBadges = [];

  String quizMode = 'comprehensive';
  int currentQuestionIndex = 0;
  List<Question> questions = [];
  int userScore = 0;
  int correctCount = 0;
  int wrongCount = 0;
  int currentStreak = 0;

  int get difficultyTime {
    switch (difficulty) {
      case 'medium':
        return 10;
      case 'hard':
        return 5;
      default:
        return 15;
    }
  }

  int get accuracy {
    if (totalAnswered == 0) return 0;
    return ((totalCorrect / totalAnswered) * 100).round();
  }

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      darkMode = p.getBool('darkMode') ?? false;
      language = p.getString('language') ?? 'ar';
      difficulty = p.getString('difficulty') ?? 'easy';
      soundOn = p.getBool('soundOn') ?? true;
      bestScore = p.getInt('bestScore') ?? 0;
      testsTaken = p.getInt('testsTaken') ?? 0;
      totalCorrect = p.getInt('totalCorrect') ?? 0;
      totalAnswered = p.getInt('totalAnswered') ?? 0;
      unlockedBadges = p.getStringList('unlockedBadges') ?? [];
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool('darkMode', darkMode);
      await p.setString('language', language);
      await p.setString('difficulty', difficulty);
      await p.setBool('soundOn', soundOn);
      await p.setInt('bestScore', bestScore);
      await p.setInt('testsTaken', testsTaken);
      await p.setInt('totalCorrect', totalCorrect);
      await p.setInt('totalAnswered', totalAnswered);
      await p.setStringList('unlockedBadges', unlockedBadges);
    } catch (_) {}
  }

  void toggleTheme() {
    darkMode = !darkMode;
    notifyListeners();
    _save();
  }

  void toggleLanguage() {
    language = language == 'ar' ? 'en' : 'ar';
    notifyListeners();
    _save();
  }

  void toggleSound() {
    soundOn = !soundOn;
    notifyListeners();
    _save();
  }

  void setDifficulty(String d) {
    difficulty = d;
    notifyListeners();
    _save();
  }

  void resetStats() {
    bestScore = 0;
    testsTaken = 0;
    totalCorrect = 0;
    totalAnswered = 0;
    unlockedBadges = [];
    newBadge = false;
    notifyListeners();
    _save();
  }

  void startQuiz(String mode) {
    quizMode = mode;
    currentQuestionIndex = 0;
    userScore = 0;
    correctCount = 0;
    wrongCount = 0;
    currentStreak = 0;
    questions = [];

    if (mode == 'comprehensive') {
      for (int a = 1; a <= 10; a++) {
        for (int b = 1; b <= 10; b++) {
          questions.add(Question(a, b));
        }
      }
    } else {
      final n = int.parse(mode);
      for (int b = 1; b <= 10; b++) {
        questions.add(Question(n, b));
      }
    }
    questions.shuffle(Random());
    questions = questions.take(10).toList();
    notifyListeners();
  }

  void answerCorrect() {
    userScore += 10;
    correctCount++;
    currentStreak++;
    _checkStreakBadges();
    notifyListeners();
  }

  void answerWrong() {
    userScore = userScore >= 2 ? userScore - 2 : 0;
    wrongCount++;
    currentStreak = 0;
    notifyListeners();
  }

  void timeoutAnswer() {
    wrongCount++;
    currentStreak = 0;
    notifyListeners();
  }

  void nextQuestion() {
    currentQuestionIndex++;
    notifyListeners();
  }

  void _checkStreakBadges() {
    if (currentStreak >= 5) _unlockBadge('streak_5');
    if (currentStreak >= 10) _unlockBadge('streak_10');
  }

  void _unlockBadge(String id) {
    if (!unlockedBadges.contains(id)) {
      unlockedBadges.add(id);
      newBadge = true;
      _save();
    }
  }

  int finishQuiz() {
    final total = correctCount + wrongCount;
    final acc = total > 0 ? ((correctCount / total) * 100).round() : 0;
    testsTaken++;
    totalCorrect += correctCount;
    totalAnswered += total;
    if (userScore > bestScore) bestScore = userScore;
    _unlockBadge('first_quiz');
    if (acc == 100) _unlockBadge('perfect_score');
    if (testsTaken >= 10) _unlockBadge('master_multiplier');
    _save();
    notifyListeners();
    return acc;
  }

  void clearNewBadgeFlag() {
    newBadge = false;
    notifyListeners();
  }

  String t(String key) => _translations[language]?[key] ?? key;

  static const Map<String, Map<String, String>> _translations = {
    'ar': {
      'appTitle': 'تعلّم جدول الضرب',
      'appSubtitle': 'التطبيق التفاعلي الذكي',
      'heroBadge': '✨ مغامرة تعلم الرياضيات الممتعة',
      'heroTitle': 'مرحباً بك يا بطل الرياضيات! 🚀',
      'heroDesc':
          'اختر جدول الضرب الذي تفضله للتمرن عليه بالبطاقات التفاعلية، أو انطلق في الاختبار الشامل لاختبار ذكائك وجمع الأوسمة الفاخرة!',
      'startComprehensiveBtn': 'ابدأ الاختبار الشامل الآن',
      'resetStatsBtnText': 'تصفير الإحصائيات',
      'statsTitle': 'إحصائياتك وإنجازاتك',
      'statBestScoreLabel': 'أفضل نتيجة:',
      'statTestsTakenLabel': 'الاختبارات المجتازة:',
      'statAccuracyLabel': 'معدل الدقة:',
      'difficultyLabel': 'مستوى سرعة وسهولة التحدي:',
      'easy': 'سهل (15ث)',
      'medium': 'متوسط (10ث)',
      'hard': 'سريع (5ث)',
      'selectTablesTitle': 'جداول الضرب من 1 إلى 10',
      'selectTablesHint': '(اضغط على أي جدول للتعلم والاستكشاف)',
      'learnSubtitle': 'اضغط على أي بطاقة لقلبها وكشف الإجابة الصحيحة 💡',
      'listenTableBtn': 'استمع للجدول',
      'testThisTableBtn': 'اختبر نفسك بهذا الجدول',
      'quizQuestionPrompt': 'ما هي النتيجة الصحيحة للعملية التالية؟',
      'quitQuizBtn': 'إنهاء الاختبار والعودة',
      'question': 'السؤال',
      'score': 'النقاط',
      'resultHeader': 'نتيجة التحدي 🏆',
      'resultScoreLabel': 'الدرجة النهائية',
      'correctCountLabel': 'الإجابات الصحيحة:',
      'wrongCountLabel': 'الإجابات الخاطئة:',
      'retryBtn': 'إعادة المحاولة',
      'backToHomeBtn': 'الرئيسية',
      'badgesModalTitle': 'الأوسمة والإنجازات',
      'closeBadgesBtn': 'حسناً',
      'table': 'جدول',
      'learn': 'تصفح وتعلم',
      'tapToReveal': 'اضغط لكشف الإجابة',
      'streak': 'سلسلة إجابات',
      'quitQuizTitle': 'إنهاء الاختبار',
      'quitQuizDesc': 'هل أنت متأكد من رغبتك في الخروج من الاختبار الحالي؟',
      'resetTitle': 'تصفير الإحصائيات',
      'resetDesc': 'هل أنت متأكد من مسح جميع درجاتك ونتائجك والأوسمة المكتسبة؟',
      'yes': 'نعم',
      'cancel': 'إلغاء',
      'feedbackHigh': 'أداء أسطوري! أنت عبقري الرياضيات الحقيقي! 🌟',
      'feedbackMid': 'ممتاز جداً! استمر في التمرين لتصل للقمة! 💪',
      'feedbackLow': 'محاولة جيدة! حاول مرة أخرى وستحقق نتيجة أفضل! 👍',
      'timeUp': 'انتهى الوقت!',
      'correctAnswer': 'الإجابة الصحيحة',
    },
    'en': {
      'appTitle': 'Learn Multiplication',
      'appSubtitle': 'Smart Interactive App',
      'heroBadge': '✨ Fun Math Learning Adventure',
      'heroTitle': 'Welcome, Math Champion! 🚀',
      'heroDesc':
          'Choose a multiplication table to practice with interactive cards, or take the comprehensive quiz to test your skills and earn badges!',
      'startComprehensiveBtn': 'Start Comprehensive Quiz',
      'resetStatsBtnText': 'Reset Stats',
      'statsTitle': 'Your Statistics',
      'statBestScoreLabel': 'Best Score:',
      'statTestsTakenLabel': 'Tests Completed:',
      'statAccuracyLabel': 'Accuracy Rate:',
      'difficultyLabel': 'Challenge Speed Level:',
      'easy': 'Easy (15s)',
      'medium': 'Medium (10s)',
      'hard': 'Fast (5s)',
      'selectTablesTitle': 'Multiplication Tables 1 to 10',
      'selectTablesHint': '(Tap any table to learn & explore)',
      'learnSubtitle': 'Tap any card to flip and reveal the correct answer 💡',
      'listenTableBtn': 'Listen to Table',
      'testThisTableBtn': 'Quiz on This Table',
      'quizQuestionPrompt': 'What is the correct answer to this equation?',
      'quitQuizBtn': 'Quit Quiz',
      'question': 'Question',
      'score': 'Score',
      'resultHeader': 'Challenge Result 🏆',
      'resultScoreLabel': 'Final Score',
      'correctCountLabel': 'Correct Answers:',
      'wrongCountLabel': 'Wrong Answers:',
      'retryBtn': 'Try Again',
      'backToHomeBtn': 'Home',
      'badgesModalTitle': 'Badges & Achievements',
      'closeBadgesBtn': 'Okay',
      'table': 'Table',
      'learn': 'Learn',
      'tapToReveal': 'Tap to reveal',
      'streak': 'Streak',
      'quitQuizTitle': 'Quit Quiz',
      'quitQuizDesc': 'Are you sure you want to exit the current quiz?',
      'resetTitle': 'Reset Statistics',
      'resetDesc':
          'Are you sure you want to clear all scores and unlocked badges?',
      'yes': 'Yes',
      'cancel': 'Cancel',
      'feedbackHigh': 'Legendary performance! You are a true math genius! 🌟',
      'feedbackMid': 'Great job! Keep practicing to reach the top! 💪',
      'feedbackLow': 'Good try! Try again and you will do even better! 👍',
      'timeUp': 'Time is up!',
      'correctAnswer': 'Correct answer',
    },
  };
}

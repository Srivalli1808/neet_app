import 'dart:async';
import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../state/state_provider.dart';
import '../theme/app_theme.dart';
import '../models/question.dart';

class TestSessionScreen extends StatefulWidget {
  const TestSessionScreen({super.key});

  @override
  State<TestSessionScreen> createState() => _TestSessionScreenState();
}

class _TestSessionScreenState extends State<TestSessionScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Start periodic timer ticks for active test countdown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startTimer();
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final appState = AppStateProvider.of(context);
      if (appState.isActiveTestRunning) {
        appState.tickTimer();
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    
    // If the test has ended/submitted, show the Scorecard view
    if (!appState.isActiveTestRunning) {
      return _buildScoreCardScreen(context, appState);
    }

    final questions = appState.activeTestQuestions;
    if (questions.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text('No questions loaded. Exiting...'),
        ),
      );
    }

    final currentIndex = appState.activeTestCurrentIndex;
    final question = questions[currentIndex];
    final selectedAnswerIndex = appState.activeTestAnswers[currentIndex];
    
    // Timer formatting
    final minutes = (appState.activeTestSecondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (appState.activeTestSecondsRemaining % 60).toString().padLeft(2, '0');

    return WillPopScope(
      onWillPop: () async {
        return await _showExitConfirmation(context, appState);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Q. ${currentIndex + 1} of ${questions.length}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () async {
              if (await _showExitConfirmation(context, appState)) {
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
          actions: [
            // Timer Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              margin: const EdgeInsets.only(right: 8.0),
              decoration: BoxDecoration(
                color: appState.activeTestSecondsRemaining < 60 
                    ? AppTheme.incorrectRed.withOpacity(0.2)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: appState.activeTestSecondsRemaining < 60
                      ? AppTheme.incorrectRed.withOpacity(0.5)
                      : Colors.transparent,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.timer_rounded,
                    color: appState.activeTestSecondsRemaining < 60 ? AppTheme.incorrectRed : AppTheme.copperOrange,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$minutes:$seconds',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: appState.activeTestSecondsRemaining < 60 ? AppTheme.incorrectRed : AppTheme.lightSilver,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                question.isMarkedForReview ? Icons.help_rounded : Icons.help_outline_rounded,
                color: question.isMarkedForReview ? Colors.amber : AppTheme.silverGray,
              ),
              tooltip: 'Mark Doubtful ❓',
              onPressed: () => appState.toggleReview(question.id),
            ),
            IconButton(
              icon: Icon(
                question.isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                color: question.isBookmarked ? AppTheme.copperOrange : AppTheme.silverGray,
              ),
              onPressed: () => appState.toggleBookmark(question.id),
            ),
          ],
        ),
        body: Column(
          children: [
            // Progress Bar
            LinearProgressIndicator(
              value: (currentIndex + 1) / questions.length,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.copperOrange),
              minHeight: 3,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Vignette Header
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.silverGray.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            question.subject,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.silverGray,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          question.category,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.copperOrange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Clinical vignette description
                    Text(
                      question.vignette,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.lightSilver,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Interactive Option Tiles
                    ...List.generate(4, (oIndex) {
                      final optionPrefix = ['A', 'B', 'C', 'D'][oIndex];
                      final isSelected = selectedAnswerIndex == oIndex;
                      
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10.0),
                        child: InkWell(
                          onTap: () => appState.selectTestOption(oIndex),
                          borderRadius: BorderRadius.circular(12),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: isSelected ? AppTheme.copperOrange.withOpacity(0.08) : AppTheme.backgroundCard,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? AppTheme.copperOrange : const Color(0xFFE2E8F0),
                                width: isSelected ? 1.5 : 1.0,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppTheme.copperOrange : const Color(0xFFE2E8F0),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    optionPrefix,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? Colors.white : AppTheme.silverGray,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    question.options[oIndex],
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isSelected ? AppTheme.copperOrange : AppTheme.lightSilver,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            // Navigation Footer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1.2)),
              ),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // PREVIOUS Button
                    OutlinedButton(
                      onPressed: currentIndex > 0 ? () => appState.previousTestQuestion() : null,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      child: const Text('PREV'),
                    ),
                    // Question index tracker indicator
                    Text(
                      '${currentIndex + 1} / ${questions.length}',
                      style: const TextStyle(fontSize: 13, color: AppTheme.silverGray, fontWeight: FontWeight.bold),
                    ),
                    // NEXT or SUBMIT Button
                    currentIndex < questions.length - 1
                        ? ElevatedButton(
                            onPressed: () => appState.nextTestQuestion(),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            ),
                            child: const Text('NEXT'),
                          )
                        : ElevatedButton(
                            onPressed: () => _showSubmitConfirmation(context, appState),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.correctGreen,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            ),
                            child: const Text('SUBMIT'),
                          ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }  // Confirm exit active test
  Future<bool> _showExitConfirmation(BuildContext context, AppState appState) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text('Quit Exam Session?'),
          content: const Text('Your current answers will be lost. Are you sure you want to end this study session?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Resume Exam', style: TextStyle(color: AppTheme.silverGray)),
            ),
            TextButton(
              onPressed: () {
                appState.quitTest();
                Navigator.pop(context, true);
              },
              child: const Text('Quit', style: TextStyle(color: AppTheme.incorrectRed, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  // Submit test confirmation dialog
  void _showSubmitConfirmation(BuildContext context, AppState appState) {
    showDialog(
      context: context,
      builder: (context) {
        final totalQuestions = appState.activeTestQuestions.length;
        final answeredQuestions = appState.activeTestAnswers.length;
        final unansweredQuestions = totalQuestions - answeredQuestions;

        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text('Submit Exam?'),
          content: Text(
            'You have answered $answeredQuestions of $totalQuestions questions.\n'
            '${unansweredQuestions > 0 ? "$unansweredQuestions question(s) are still unanswered." : "All questions answered!"}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Review', style: TextStyle(color: AppTheme.silverGray)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                appState.submitTest();
                // Set periodic timer to cancel
                _timer?.cancel();
              },
              child: const Text('Submit Now', style: TextStyle(color: AppTheme.copperOrange, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildScoreCardScreen(BuildContext context, AppState appState) {
    final questions = appState.activeTestQuestions;
    final answers = appState.activeTestAnswers;
    
    int correctCount = 0;
    int doubtfulCount = 0;
    final wrongQuestions = <Question>[];
    final doubtfulQuestions = <Question>[];
    final unansweredQuestions = <Question>[];

    for (int i = 0; i < questions.length; i++) {
      final userAns = answers[i] ?? -1;
      final isCorrect = userAns == questions[i].correctOptionIndex;
      if (answers.containsKey(i)) {
        if (isCorrect) {
          correctCount++;
        } else {
          wrongQuestions.add(questions[i]);
        }
      } else {
        unansweredQuestions.add(questions[i]);
      }
      
      if (questions[i].isMarkedForReview) {
        doubtfulCount++;
        doubtfulQuestions.add(questions[i]);
      }
    }
    
    final attemptedCount = answers.length;
    final wrongCount = wrongQuestions.length;
    final marksScore = (correctCount * 4) - (wrongCount * 1);
    final maxMarks = questions.length * 4;
    
    // Subject Performance Analytics
    final Map<String, List<bool>> subjectPerformance = {};
    for (int i = 0; i < questions.length; i++) {
      final q = questions[i];
      if (answers.containsKey(i)) {
        final isCorrect = answers[i] == q.correctOptionIndex;
        subjectPerformance.putIfAbsent(q.subject, () => []);
        subjectPerformance[q.subject]!.add(isCorrect);
      } else {
        // Skips count towards analysis as wrong/skipped area
        subjectPerformance.putIfAbsent(q.subject, () => []);
        subjectPerformance[q.subject]!.add(false);
      }
    }

    final List<String> strongSubjects = [];
    final List<String> weakSubjects = [];

    subjectPerformance.forEach((subject, results) {
      final correct = results.where((r) => r).length;
      final total = results.length;
      final accuracy = correct / total;
      final percent = (accuracy * 100).toInt();
      if (accuracy >= 0.70) {
        strongSubjects.add("$subject ($percent%)");
      } else {
        weakSubjects.add("$subject ($percent%)");
      }
    });

    final accuracyPercent = questions.isNotEmpty
        ? ((correctCount / questions.length) * 100).toInt()
        : 0;
 
    String grade;
    String performanceMessage;
 
    if (accuracyPercent >= 90) {
      grade = "A+";
      performanceMessage = "Outstanding Performance";
    } else if (accuracyPercent >= 75) {
      grade = "A";
      performanceMessage = "Excellent Performance";
    } else if (accuracyPercent >= 60) {
      grade = "B";
      performanceMessage = "Good Job";
    } else if (accuracyPercent >= 40) {
      grade = "C";
      performanceMessage = "Keep Practicing";
    } else {
      grade = "D";
      performanceMessage = "Needs Improvement";
    }
 
    return Scaffold(
      appBar: AppBar(
        title: const Text('Result Analysis'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Radial Score Gauge
              Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                ),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 120,
                          height: 120,
                          child: CircularProgressIndicator(
                            value: accuracyPercent / 100,
                            strokeWidth: 10,
                            backgroundColor: const Color(0xFFE2E8F0),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              accuracyPercent >= 75
                                  ? AppTheme.correctGreen
                                  : accuracyPercent >= 50
                                      ? AppTheme.copperOrange
                                      : AppTheme.incorrectRed,
                            ),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$accuracyPercent%',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.lightSilver,
                              ),
                            ),
                            Text(
                              grade,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.copperOrange,
                              ),
                            ),
                            const Text(
                              'ACCURACY',
                              style: TextStyle(
                                  fontSize: 9,
                                color: AppTheme.silverGray,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      performanceMessage,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.copperOrange,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Marks Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.lightCopper,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.copperOrange.withOpacity(0.3)),
                      ),
                      child: Text(
                        'Score: $marksScore/$maxMarks Marks',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppTheme.copperOrange,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        _buildStatBox(
                          'CORRECT',
                          '$correctCount',
                          AppTheme.correctGreen,
                        ),
                        _buildStatBox(
                          'INCORRECT',
                          '$wrongCount',
                          AppTheme.incorrectRed,
                        ),
                        _buildStatBox(
                          'DOUBTFUL',
                          '$doubtfulCount',
                          Colors.amber[700]!,
                        ),
                        _buildStatBox(
                          'UNANSWERED',
                          '${unansweredQuestions.length}',
                          AppTheme.silverGray,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Subject Performance Analytics Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Subject Performance Analytics',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.lightSilver),
                    ),
                    const SizedBox(height: 12),
                    if (strongSubjects.isNotEmpty) ...[
                      Row(
                        children: const [
                          Icon(Icons.check_circle_rounded, color: AppTheme.correctGreen, size: 16),
                          SizedBox(width: 8),
                          Text('Strong Subjects 💪', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.correctGreen)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.only(left: 24.0),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: strongSubjects.map((s) => Chip(
                            label: Text(s, style: const TextStyle(fontSize: 10, color: AppTheme.correctGreen, fontWeight: FontWeight.bold)),
                            backgroundColor: const Color(0xFFECFDF5),
                            side: BorderSide.none,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          )).toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (weakSubjects.isNotEmpty) ...[
                      Row(
                        children: const [
                          Icon(Icons.warning_amber_rounded, color: AppTheme.incorrectRed, size: 16),
                          SizedBox(width: 8),
                          Text('Weak Subjects ⚠️', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.incorrectRed)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.only(left: 24.0),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: weakSubjects.map((s) => Chip(
                            label: Text(s, style: const TextStyle(fontSize: 10, color: AppTheme.incorrectRed, fontWeight: FontWeight.bold)),
                            backgroundColor: const Color(0xFFFEE2E2),
                            side: BorderSide.none,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          )).toList(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Re-attempt Action Buttons Panel
              if (wrongQuestions.isNotEmpty || doubtfulQuestions.isNotEmpty || unansweredQuestions.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: AppTheme.lightCopper,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.copperOrange.withOpacity(0.2)),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Practice Makes Perfect! 🎯',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: AppTheme.copperOrange),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          if (wrongQuestions.isNotEmpty)
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.incorrectRed,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              ),
                              onPressed: () {
                                appState.startCustomQuestionTest(wrongQuestions, 10);
                              },
                              icon: const Icon(Icons.refresh_rounded, size: 16),
                              label: const Text(
                                'Re-attempt Wrong',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          if (doubtfulQuestions.isNotEmpty)
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber[700],
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              ),
                              onPressed: () {
                                appState.startCustomQuestionTest(doubtfulQuestions, 10);
                              },
                              icon: const Icon(Icons.help_center_rounded, size: 16),
                              label: const Text(
                                'Re-attempt Doubtful',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          if (unansweredQuestions.isNotEmpty)
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF3B82F6),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              ),
                              onPressed: () {
                                appState.startCustomQuestionTest(unansweredQuestions, 10);
                              },
                              icon: const Icon(Icons.av_timer_rounded, size: 16),
                              label: const Text(
                                'Re-attempt Unanswered Questions ⏱️',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
 
              // Review header
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'QUESTION BY QUESTION REVIEW',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    color: AppTheme.silverGray,
                  ),
                ),
              ),
              const SizedBox(height: 12),
 
              // Question Review List
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: questions.length,
                itemBuilder: (context, qIndex) {
                  final q = questions[qIndex];
                  final userAns = answers[qIndex] ?? -1;
                  final isCorrect = userAns == q.correctOptionIndex;
 
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12.0),
                    child: ExpansionTile(
                      collapsedIconColor: AppTheme.silverGray,
                      iconColor: AppTheme.copperOrange,
                      title: Row(
                        children: [
                          Icon(
                            isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                            color: isCorrect ? AppTheme.correctGreen : AppTheme.incorrectRed,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Question ${qIndex + 1}',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                          if (q.isMarkedForReview) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'Doubtful ❓',
                                style: TextStyle(color: Colors.amber, fontSize: 9, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(left: 28.0),
                        child: Text(
                          q.subject,
                          style: const TextStyle(fontSize: 11, color: AppTheme.silverGray),
                        ),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                q.vignette,
                                style: const TextStyle(fontSize: 13, color: AppTheme.lightSilver, height: 1.4),
                              ),
                              const SizedBox(height: 12),
                              // Options Review
                              ...List.generate(4, (optIndex) {
                                final optPrefix = ['A', 'B', 'C', 'D'][optIndex];
                                final isOptionCorrect = optIndex == q.correctOptionIndex;
                                final isOptionSelected = optIndex == userAns;
 
                                Color tileBorder = Colors.transparent;
                                Color textClr = AppTheme.lightSilver;
 
                                if (isOptionCorrect) {
                                  tileBorder = AppTheme.correctGreen;
                                  textClr = AppTheme.correctGreen;
                                } else if (isOptionSelected) {
                                  tileBorder = AppTheme.incorrectRed;
                                  textClr = AppTheme.incorrectRed;
                                }
 
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  margin: const EdgeInsets.only(bottom: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(6),
                                    border: tileBorder != Colors.transparent
                                        ? Border.all(color: tileBorder, width: 1.2)
                                        : null,
                                  ),
                                  child: Row(
                                    children: [
                                      Text('$optPrefix:  ', style: TextStyle(fontWeight: FontWeight.bold, color: textClr)),
                                      Expanded(
                                        child: Text(
                                          q.options[optIndex],
                                          style: TextStyle(fontSize: 12, color: textClr),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                              const SizedBox(height: 12),
                              // Explanation Panel
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'EXPLANATION:',
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.copperOrange),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      q.explanation,
                                      style: const TextStyle(fontSize: 11.5, color: AppTheme.silverGray, height: 1.3),
                                    ),
                                    const SizedBox(height: 12),
 
                                    const Text(
                                      'HIGH YIELD FACTS',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.copperOrange,
                                      ),
                                    ),
 
                                    const SizedBox(height: 8),
 
                                    ...q.highYieldFacts.map(
                                      (fact) => Padding(
                                        padding: const EdgeInsets.only(bottom: 6),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Icon(
                                              Icons.star_rounded,
                                              size: 14,
                                              color: AppTheme.copperOrange,
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                fact,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: AppTheme.lightSilver,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              // Exit button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    appState.quitTest();
                    Navigator.pop(context);
                  },
                  child: const Text('BACK TO DASHBOARD'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
 
  Widget _buildStatBox(String label, String value, Color clr) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: clr),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 9, color: AppTheme.silverGray, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

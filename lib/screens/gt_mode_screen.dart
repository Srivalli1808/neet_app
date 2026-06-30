import 'package:flutter/material.dart';
import '../state/state_provider.dart';
import '../theme/app_theme.dart';
import 'test_session_screen.dart';

class GTModeScreen extends StatelessWidget {
  const GTModeScreen({super.key});

  final List<Map<String, dynamic>> _mockTests = const [
    {
      'title': 'NEET PG National Mock GT-1',
      'category': 'NEET PG',
      'questions': 15,
      'duration': 20,
      'syllabus': 'All 19 Subjects',
      'difficulty': 'Moderate-Hard',
    },
    {
      'title': 'INI-CET Speed Run GT-3',
      'category': 'INI-CET',
      'questions': 10,
      'duration': 12,
      'syllabus': 'Clinical Focus',
      'difficulty': 'Hard',
    },
    {
      'title': 'FMGE High-Yield GT-4',
      'category': 'FMGE',
      'questions': 20,
      'duration': 25,
      'syllabus': 'Clinical & Pre-Clinical',
      'difficulty': 'Moderate',
    },
    {
      'title': 'UPSC CMS Mock Session GT-2',
      'category': 'UPSC CMS',
      'questions': 15,
      'duration': 18,
      'syllabus': 'Medicine, OBG, Peds, PSM',
      'difficulty': 'Easy-Moderate',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grand Test Mode'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // GT Explanation Header Banner
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: AppTheme.backgroundCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.silverGray.withOpacity(0.3),
                  width: 1.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.military_tech_rounded, color: AppTheme.copperOrange, size: 24),
                      const SizedBox(width: 8),
                      const Text(
                        'Simulation Environment',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.lightSilver,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Grand Tests are full-syllabus exam simulations designed to evaluate your speed, accuracy, and subject stamina. Prepare like it is the final exam.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.silverGray,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'AVAILABLE SIMULATIONS',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                color: AppTheme.silverGray,
              ),
            ),
            const SizedBox(height: 12),

            // Map list of mock tests
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _mockTests.length,
              itemBuilder: (context, index) {
                final test = _mockTests[index];
                
                // Color mapping
                Color cardAccent = AppTheme.copperOrange;
                if (test['category'] == 'INI-CET') cardAccent = AppTheme.silverGray;
                if (test['category'] == 'FMGE') cardAccent = AppTheme.bronzeCopper;
                if (test['category'] == 'UPSC CMS') cardAccent = const Color(0xFF708090);

                return Container(
                  margin: const EdgeInsets.only(bottom: 14.0),
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: cardAccent.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              test['category'] as String,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: cardAccent,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.flash_on_rounded, color: Colors.amber, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                test['difficulty'] as String,
                                style: const TextStyle(fontSize: 11, color: AppTheme.silverGray),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        test['title'] as String,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.lightSilver,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildSpecItem(Icons.help_center_rounded, '${test['questions']} Q\'s'),
                          _buildSpecItem(Icons.hourglass_bottom_rounded, '${test['duration']} Mins'),
                          _buildSpecItem(Icons.menu_book_rounded, test['syllabus'] as String),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cardAccent,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () {
                            // Configure AppState parameters based on the mock details
                            appState.selectedSubjects.clear();
                            appState.updateQuestionCount(test['questions'] as int);
                            appState.updateTimeMinutes(test['duration'] as int);
                            
                            // Launch custom exam with configured details
                            appState.startCustomTest();
                            
                            // Open active session
                            Navigator.push(
                              context,
                              AppTheme.slideUpRoute(const TestSessionScreen()),
                            );
                          },
                          child: const Text('START GT SESSION'),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.silverGray, size: 14),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 11, color: AppTheme.silverGray),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../state/state_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/heatmap_grid.dart';
import 'bookmarks_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final totalBookmarks = appState.bookmarkedQuestions.length;

    // Subject strength mocks
    final List<Map<String, dynamic>> subjectStrengths = [
      {'name': 'Pathology', 'score': 0.85, 'level': 'Excellent'},
      {'name': 'Biochemistry', 'score': 0.78, 'level': 'Strong'},
      {'name': 'Pharmacology', 'score': 0.72, 'level': 'Strong'},
      {'name': 'Anatomy', 'score': 0.60, 'level': 'Moderate'},
      {'name': 'Pediatrics', 'score': 0.45, 'level': 'Needs Review'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dr. Profile'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppTheme.incorrectRed),
            tooltip: 'Logout',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    backgroundColor: Colors.white,
                    title: const Text('Confirm Logout'),
                    content: const Text('Are you sure you want to log out of your session?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel', style: TextStyle(color: AppTheme.silverGray)),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          appState.logout();
                        },
                        child: const Text('Logout', style: TextStyle(color: AppTheme.incorrectRed, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // User Header Profile Card
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: AppTheme.backgroundCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.0),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 28,
                        backgroundColor: AppTheme.copperOrange,
                        child: Text(
                          'DS',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'NEET Aspirant',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.lightSilver,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Postgraduate Medical Aspirant',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.copperOrange.withOpacity(0.9),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Target Exam: NEET PG / INI-CET Nov 2026',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppTheme.silverGray,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // User stats counters
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatCounter('Average Accuracy', '78%', AppTheme.correctGreen),
                      _buildStatCounter('MCQs Attempted', '412', AppTheme.copperOrange),
                      _buildStatCounter('Study Streak', '5 Days', Colors.amber),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Color(0xFFF1F5F9), height: 1),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => appState.logout(),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.logout_rounded, size: 16, color: AppTheme.incorrectRed),
                        SizedBox(width: 6),
                        Text(
                          'Logout ➔',
                          style: TextStyle(
                            color: AppTheme.incorrectRed,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Bookmarked Qs Shortcut Card
            Card(
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.copperOrange.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.bookmark_rounded, color: AppTheme.copperOrange),
                ),
                title: const Text(
                  'Bookmarked Questions',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '$totalBookmarks items saved for revision',
                  style: const TextStyle(fontSize: 11, color: AppTheme.silverGray),
                ),
                trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.silverGray),
                onTap: () {
                  Navigator.push(context, AppTheme.slideRightRoute(const BookmarksScreen()));
                },
              ),
            ),
            const SizedBox(height: 24),

            // Heatmap Calendar Grid
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: AppTheme.backgroundCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.0),
              ),
              child: const HeatmapGrid(),
            ),
            const SizedBox(height: 24),

            // Subject Strengths Progress Cards
            const Text(
              'SUBJECT-WISE PROFICIENCY',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                color: AppTheme.silverGray,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: AppTheme.backgroundCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.0),
              ),
              child: Column(
                children: List.generate(subjectStrengths.length, (sIndex) {
                  final subj = subjectStrengths[sIndex];
                  final double val = subj['score'] as double;
                  final String name = subj['name'] as String;
                  final String lvl = subj['level'] as String;

                  // color
                  Color lvlColor = AppTheme.silverGray;
                  if (lvl == 'Excellent') lvlColor = AppTheme.correctGreen;
                  if (lvl == 'Strong') lvlColor = AppTheme.copperOrange;
                  if (lvl == 'Needs Review') lvlColor = AppTheme.incorrectRed;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.lightSilver,
                              ),
                            ),
                            Text(
                              '$lvl (${(val * 100).toInt()}%)',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: lvlColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: val,
                            minHeight: 6,
                            backgroundColor: const Color(0xFFE2E8F0),
                            valueColor: AlwaysStoppedAnimation<Color>(lvlColor),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCounter(String label, String value, Color textClr) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textClr,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppTheme.silverGray,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

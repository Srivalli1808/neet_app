import 'package:flutter/material.dart';
import '../state/state_provider.dart';
import '../theme/app_theme.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final bookmarks = appState.bookmarkedQuestions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmarked Questions'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: bookmarks.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.bookmark_border_rounded,
                        size: 64,
                        color: AppTheme.silverGray.withOpacity(0.3),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No Bookmarks Yet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.lightSilver,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Questions you bookmark during test prep will show up here for quick revision.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.silverGray,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: bookmarks.length,
                itemBuilder: (context, index) {
                  final q = bookmarks[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12.0),
                    child: ExpansionTile(
                      collapsedIconColor: AppTheme.silverGray,
                      iconColor: AppTheme.copperOrange,
                      title: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.copperOrange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              q.category,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.copperOrange,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              q.subject,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.lightSilver,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.bookmark_remove_rounded, color: AppTheme.copperOrange, size: 20),
                        onPressed: () => appState.toggleBookmark(q.id),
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
                              // Options
                              ...List.generate(4, (optIndex) {
                                final optPrefix = ['A', 'B', 'C', 'D'][optIndex];
                                final isCorrect = optIndex == q.correctOptionIndex;
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  margin: const EdgeInsets.only(bottom: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(6),
                                    border: isCorrect
                                        ? Border.all(color: AppTheme.correctGreen, width: 1.0)
                                        : null,
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        '$optPrefix:  ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: isCorrect ? AppTheme.correctGreen : AppTheme.lightSilver,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          q.options[optIndex],
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: isCorrect ? AppTheme.correctGreen : AppTheme.lightSilver,
                                          ),
                                        ),
                                      ),
                                      if (isCorrect)
                                        const Icon(Icons.check_circle_rounded, color: AppTheme.correctGreen, size: 16),
                                    ],
                                  ),
                                );
                              }),
                              const SizedBox(height: 12),
                              // Explanation
                              Container(
                                width: double.infinity,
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
                                      'EXPLANATION & ANALYSIS:',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.copperOrange,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      q.explanation,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppTheme.silverGray,
                                        height: 1.3,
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
      ),
    );
  }
}

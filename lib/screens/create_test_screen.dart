import 'package:flutter/material.dart';
import '../state/state_provider.dart';
import '../theme/app_theme.dart';
import 'test_session_screen.dart';

class CreateTestScreen extends StatefulWidget {
  final String? preselectedCategory;

  const CreateTestScreen({super.key, this.preselectedCategory});

  @override
  State<CreateTestScreen> createState() => _CreateTestScreenState();
}

class _CreateTestScreenState extends State<CreateTestScreen> {
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.preselectedCategory;
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Custom Test'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Category Indicator / Selector
              const Text(
                'EXAM MODE',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                  color: AppTheme.silverGray,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                ),
                child: Row(
                  children: [
                    Icon(
                      _selectedCategory == null ? Icons.category_rounded : Icons.school_rounded,
                      color: AppTheme.copperOrange,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _selectedCategory ?? 'All Medical Exams (NEET PG / INI-CET Focus)',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.lightSilver,
                        ),
                      ),
                    ),
                    if (widget.preselectedCategory == null) ...[
                      DropdownButton<String>(
                        dropdownColor: AppTheme.backgroundCard,
                        underline: const SizedBox(),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.silverGray),
                        items: ['NEET PG', 'INI-CET', 'FMGE', 'UPSC CMS', 'All'].map((String val) {
                          return DropdownMenuItem<String>(
                            value: val,
                            child: Text(val, style: const TextStyle(fontSize: 13, color: AppTheme.lightSilver)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedCategory = (val == 'All' ? null : val);
                          });
                        },
                      )
                    ]
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 2. Select Subjects
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'SELECT SUBJECTS',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: AppTheme.silverGray,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        if (appState.selectedSubjects.length == appState.availableSubjects.length) {
                          appState.selectedSubjects.clear();
                        } else {
                          appState.selectedSubjects = List.from(appState.availableSubjects);
                        }
                      });
                    },
                    child: Text(
                      appState.selectedSubjects.length == appState.availableSubjects.length
                          ? 'Deselect All'
                          : 'Select All',
                      style: const TextStyle(fontSize: 12, color: AppTheme.copperOrange, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: appState.availableSubjects.map((subject) {
                  final isSelected = appState.selectedSubjects.contains(subject);
                  return FilterChip(
                    label: Text(
                      subject,
                      style: TextStyle(
                        fontSize: 12,
                        color: isSelected ? Colors.white : AppTheme.lightSilver,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppTheme.copperOrange,
                    checkmarkColor: Colors.white,
                    backgroundColor: AppTheme.backgroundCard,
                    side: BorderSide(
                      color: isSelected ? AppTheme.copperOrange : const Color(0xFFE2E8F0),
                      width: 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    onSelected: (bool selected) {
                      appState.toggleSubjectSelection(subject);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // 3. Question Count
              const Text(
                'NUMBER OF QUESTIONS',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                  color: AppTheme.silverGray,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [5, 10, 15, 20, 30].map((count) {
                  final isSelected = appState.selectedQuestionCount == count;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => appState.updateQuestionCount(count),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                        decoration: BoxDecoration(
                          color: isSelected ? AppTheme.copperOrange : AppTheme.backgroundCard,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? AppTheme.copperOrange : const Color(0xFFE2E8F0),
                            width: 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? Colors.white : AppTheme.lightSilver,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // 4. Timer Setup
              const Text(
                'TIME LIMIT (MINUTES)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                  color: AppTheme.silverGray,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [5, 10, 15, 20, 30].map((minutes) {
                  final isSelected = appState.selectedTimeMinutes == minutes;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => appState.updateTimeMinutes(minutes),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                        decoration: BoxDecoration(
                          color: isSelected ? AppTheme.copperOrange : AppTheme.backgroundCard,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? AppTheme.copperOrange : const Color(0xFFE2E8F0),
                            width: 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${minutes}m',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? Colors.white : AppTheme.lightSilver,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 40),

              // 5. Start Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Start test in AppState
                    appState.startCustomTest();
                    // Navigate to Test Session
                    Navigator.pushReplacement(
                      context,
                      AppTheme.slideUpRoute(const TestSessionScreen()),
                    );
                  },
                  icon: const Icon(Icons.play_arrow_rounded, size: 24),
                  label: const Text('LAUNCH EXAM SESSION'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

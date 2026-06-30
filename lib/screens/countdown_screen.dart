import 'package:flutter/material.dart';
import '../state/state_provider.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/exam_countdown.dart';

class CountdownScreen extends StatelessWidget {
  const CountdownScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final exams = appState.examCountdowns;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exam Countdown Timeline'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCountdownDialog(context, appState),
        backgroundColor: AppTheme.copperOrange,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Create Custom Countdown 📅'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 80.0), // space for FAB
          children: [
            // Header Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFECE0), Color(0xFFFFFFFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.copperOrange.withOpacity(0.3), width: 1.2),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.copperOrange.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.notification_important_rounded, color: AppTheme.copperOrange, size: 24),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Stay Ahead of the Schedule',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.lightSilver,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Configure countdowns for upcoming medical recruitment and postgraduate entrance exams to fine-tune your study schedule.',
                          style: TextStyle(
                            fontSize: 11,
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
            const SizedBox(height: 24),
            
            const Text(
              'UPCOMING EXAMS',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                color: AppTheme.silverGray,
              ),
            ),
            const SizedBox(height: 12),

            // Map list of countdowns
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: exams.length,
              itemBuilder: (context, index) {
                final exam = exams[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: ExamCountdown(
                    name: exam['name'] as String,
                    examDate: exam['date'] as DateTime,
                    color: exam['color'] as Color,
                    totalDays: exam['totalDays'] as int,
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // High Yield Revision Advice
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.backgroundCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.tips_and_updates_rounded, color: AppTheme.bronzeCopper, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Strategic Revision Checklist',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.lightSilver),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildBulletItem('Complete your first system-wise reading and compile bookmarks.'),
                  _buildBulletItem('Attempt subject tests, generate custom exams, and solve past years question banks.'),
                  _buildBulletItem('Take full mock Grand Tests in GT Mode to build stamina and speed.'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddCountdownDialog(BuildContext context, AppState appState) {
    final TextEditingController nameController = TextEditingController();
    DateTime? selectedDate;
    Color selectedColor = AppTheme.copperOrange;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final dateStr = selectedDate == null
                ? "No date chosen"
                : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}";

            return AlertDialog(
              backgroundColor: Colors.white,
              title: const Text('Create Custom Countdown', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.lightSilver)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Exam Name', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nameController,
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'e.g., INI-CET May 2027',
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Exam Date', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().add(const Duration(days: 30)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
                      );
                      if (picked != null) {
                        setState(() {
                          selectedDate = picked;
                        });
                      }
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(dateStr, style: const TextStyle(fontSize: 13, color: Color(0xFF334155))),
                          const Icon(Icons.calendar_month_rounded, color: AppTheme.copperOrange, size: 20),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Color Theme', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _colorPickerOption(setState, selectedColor, AppTheme.copperOrange, (c) => selectedColor = c),
                      _colorPickerOption(setState, selectedColor, const Color(0xFF10B981), (c) => selectedColor = c),
                      _colorPickerOption(setState, selectedColor, const Color(0xFF3B82F6), (c) => selectedColor = c),
                      _colorPickerOption(setState, selectedColor, const Color(0xFF8B5CF6), (c) => selectedColor = c),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: AppTheme.silverGray)),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isNotEmpty && selectedDate != null) {
                      appState.addExamCountdown(name, selectedDate!, selectedColor);
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter exam name and pick a date')),
                      );
                    }
                  },
                  child: const Text('ADD'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _colorPickerOption(StateSetter setState, Color current, Color color, Function(Color) onSelect) {
    final isSelected = current == color;
    return GestureDetector(
      onTap: () {
        setState(() {
          onSelect(color);
        });
      },
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: isSelected ? Border.all(color: const Color(0xFF0F172A), width: 2) : null,
        ),
      ),
    );
  }

  Widget _buildBulletItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: AppTheme.copperOrange, fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 11.5, color: AppTheme.silverGray, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../state/state_provider.dart';
import '../theme/app_theme.dart';

class HeatmapGrid extends StatelessWidget {
  const HeatmapGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final activity = appState.studyActivity;

    // Calculate dates for a 20-week grid
    // 20 weeks * 7 days = 140 days
    final now = DateTime.now();
    
    // We want the grid to end on the current day, aligned so rows represent weekdays (Mon-Sun)
    // To make it simple: let's start the grid 140 days ago, aligned to the nearest preceding Monday
    final daysToRender = 140;
    final startDate = now.subtract(Duration(days: daysToRender));
    final weekdayOffset = startDate.weekday - 1; // days since Monday
    final gridStartDate = startDate.subtract(Duration(days: weekdayOffset));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Activity Heatmap',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.lightSilver,
              ),
            ),
            Row(
              children: [
                const Text('Less ', style: TextStyle(fontSize: 11, color: AppTheme.silverGray)),
                _buildLegendBox(0),
                _buildLegendBox(1),
                _buildLegendBox(2),
                _buildLegendBox(3),
                _buildLegendBox(4),
                const Text(' More', style: TextStyle(fontSize: 11, color: AppTheme.silverGray)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Horizontally scrollable grid
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          reverse: true, // Scroll to end (today) by default
          child: Padding(
            padding: const EdgeInsets.only(bottom: 6.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Weekday labels column
                Padding(
                  padding: const EdgeInsets.only(top: 18.0, right: 6.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('M', style: TextStyle(fontSize: 9, color: AppTheme.silverGray)),
                      SizedBox(height: 12),
                      Text('W', style: TextStyle(fontSize: 9, color: AppTheme.silverGray)),
                      SizedBox(height: 12),
                      Text('F', style: TextStyle(fontSize: 9, color: AppTheme.silverGray)),
                    ],
                  ),
                ),
                // Grid structure: List of columns, each containing 7 rows
                Row(
                  children: List.generate(20, (colIndex) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.0),
                      child: Column(
                        children: [
                          // Optional Month Label at the top of the column
                          _buildMonthLabel(gridStartDate.add(Duration(days: colIndex * 7))),
                          ...List.generate(7, (rowIndex) {
                            final cellDate = gridStartDate.add(
                              Duration(days: colIndex * 7 + rowIndex),
                            );
                            
                            // Don't draw future dates
                            final isFuture = cellDate.isAfter(now);
                            
                            final dateKey = "${cellDate.year}-${cellDate.month.toString().padLeft(2, '0')}-${cellDate.day.toString().padLeft(2, '0')}";
                            final activityCount = isFuture ? 0 : (activity[dateKey] ?? 0);

                            return _buildGridCell(cellDate, activityCount, isFuture);
                          }),
                        ],
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthLabel(DateTime columnStartDate) {
    // Only show month abbreviation if this column starts in a new month or is the first column
    final isNewMonth = columnStartDate.day <= 7;
    String monthText = '';
    
    if (isNewMonth) {
      final List<String> months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      monthText = months[columnStartDate.month - 1];
    }

    return Container(
      height: 14,
      alignment: Alignment.bottomLeft,
      child: Text(
        monthText,
        style: const TextStyle(fontSize: 8, color: AppTheme.silverGray),
      ),
    );
  }

  Widget _buildGridCell(DateTime date, int count, bool isFuture) {
    Color cellColor;
    
    if (isFuture) {
      cellColor = Colors.transparent;
    } else if (count == 0) {
      cellColor = const Color(0xFFE2E8F0); // Light empty cell
    } else if (count == 1) {
      cellColor = AppTheme.copperOrange.withOpacity(0.25);
    } else if (count == 2) {
      cellColor = AppTheme.copperOrange.withOpacity(0.5);
    } else if (count == 3) {
      cellColor = AppTheme.copperOrange.withOpacity(0.75);
    } else {
      cellColor = AppTheme.copperOrange; // High activity
    }

    return Tooltip(
      message: isFuture 
          ? '' 
          : "${date.day}/${date.month}/${date.year}: $count tasks completed",
      child: Container(
        width: 10,
        height: 10,
        margin: const EdgeInsets.symmetric(vertical: 2.0),
        decoration: BoxDecoration(
          color: cellColor,
          borderRadius: BorderRadius.circular(2),
          border: count == 0 && !isFuture
              ? Border.all(color: const Color(0xFFCBD5E1), width: 0.5)
              : null,
        ),
      ),
    );
  }

  Widget _buildLegendBox(int level) {
    Color cellColor;
    if (level == 0) {
      cellColor = const Color(0xFFE2E8F0);
    } else if (level == 1) {
      cellColor = AppTheme.copperOrange.withOpacity(0.25);
    } else if (level == 2) {
      cellColor = AppTheme.copperOrange.withOpacity(0.5);
    } else if (level == 3) {
      cellColor = AppTheme.copperOrange.withOpacity(0.75);
    } else {
      cellColor = AppTheme.copperOrange;
    }

    return Container(
      width: 9,
      height: 9,
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      decoration: BoxDecoration(
        color: cellColor,
        borderRadius: BorderRadius.circular(1.5),
        border: level == 0 
            ? Border.all(color: const Color(0xFFCBD5E1), width: 0.5) 
            : null,
      ),
    );
  }
}

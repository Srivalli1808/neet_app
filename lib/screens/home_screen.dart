import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../state/state_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/fact_slider.dart';
import 'create_test_screen.dart';
import 'bookmarks_screen.dart';
import 'countdown_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final pyq = appState.questions.isNotEmpty ? appState.questions[0] : null;

    return Scaffold(
      // Left Side Drawer for Hamburger Menu
      drawer: _buildDrawer(context),
      appBar:AppBar( 
        leading: Builder(
           builder: (context) => IconButton( 
            icon: const Icon(Icons.menu_rounded, size: 28),
             onPressed: () => Scaffold.of(context).openDrawer(),
              ),
               ),
                title: Row( mainAxisSize: MainAxisSize.min,
                 children: [ //Stethoscope/Heartbeat wave icon representing "Sinus" ,
                 Icon(Icons.insights_rounded,
                  color: AppTheme.copperOrange, size: 24), 
                  const SizedBox(width: 6),
                   RichText( text: const TextSpan( 
                    style: TextStyle(fontSize: 20,
                     fontWeight: FontWeight.bold, 
                     letterSpacing: 0.5), 
                     children: [
                       TextSpan(text: 'SINUS ', 
                       style: TextStyle(color: AppTheme.copperOrange)), 
                       TextSpan(text: 'CORE', 
                       style: TextStyle(color: AppTheme.silverGray)),
                        ], 
                        ), 
                        ),
                         ],
                          ), 
                          actions: [ //User Avatar with "Dr. User" badge
                           GestureDetector( 
                            onTap: ()
                             { appState.currentIndex = 2; 
                             //Navigate to Profile
                              }, 
                             child: Container( margin: const EdgeInsets.only(right: 12.0),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), 
                              decoration: BoxDecoration( color: AppTheme.lightCopper, 
                              borderRadius: BorderRadius.circular(20),
                               border: Border.all(color: AppTheme.copperOrange.withOpacity(0.3), 
                               width: 1), ), 
                               child:
                                Row( children: 
                                const [ CircleAvatar( radius: 12, 
                                backgroundColor: AppTheme.copperOrange,
                                 child: Icon( Icons.person_outline_rounded,
                                  size: 13, color: Colors.white, ),
                                   ), 
                                   SizedBox(width: 4),
                                    Text( 'User', 
                                    style: TextStyle(fontSize: 11,
                                     fontWeight: FontWeight.bold, 
                                     color: AppTheme.lightSilver), 
                                     ), 
                                     ], 
                                     ),
                                      ), 
                                      ), 
                                       //Study Streak Icon (bell/streak from sketch)
                                        Padding( padding: const EdgeInsets.only(right: 16.0), 
                                        child: Stack( alignment: Alignment.center,
                                         children: [ Icon(Icons.local_fire_department_rounded, 
                                         color: AppTheme.copperOrange, size: 28), 
                                         Positioned( right: 0, top: 0, 
                                         child: Container( padding: const EdgeInsets.all(2),
                                          decoration: const BoxDecoration( color: Colors.red, 
                                          shape: BoxShape.circle, 
                                          ),
                                           constraints: const BoxConstraints(minWidth: 12, minHeight: 12), 
                                           child: const Text( '5',
                                            style: TextStyle(color: Colors.white,
                                            
                                           fontSize: 8, fontWeight: FontWeight.bold), 
                                           textAlign: TextAlign.center,
                                            ),
                                             ),
                                              ),
                                               ],
                                                ),
                                                 ),
                                                  ],
                                                   ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [ 
              // 1. PYQ BANK SECTION
              const Text(
                'PYQ BANK',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: AppTheme.lightSilver,
                ),
              ),
              const SizedBox(height: 12),
              GridPaper(
                // Grid layout for NEET PG, INICET, FMGE, UPSC CMS
                color: Colors.transparent,
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 2.1,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: [
                    _buildPYQBankCard(context, 'NEET PG', Icons.school_rounded, AppTheme.copperOrange),
                    _buildPYQBankCard(context, 'INI-CET', Icons.healing_rounded, AppTheme.silverGray),
                    _buildPYQBankCard(context, 'FMGE', Icons.language_rounded, AppTheme.bronzeCopper),
                    _buildPYQBankCard(context, 'UPSC CMS', Icons.business_center_rounded, const Color(0xFF708090)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              const SizedBox(height: 25),
              

              // 2. PYQ OF THE DAY SECTION
              if (pyq != null) ...[
                const Text(
                  'PYQ OF THE DAY',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    color: AppTheme.lightSilver,
                  ),
                ),
                const SizedBox(height: 12),
                _buildPYQOfTheDayCard(context, appState, pyq),
                const SizedBox(height: 24),
              ],

              // 3. MIDDLE DUAL ROW (Fact / Today's Plan)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Fact Card
                  const Expanded(
                    child: FactSlider(),
                  ),
                  const SizedBox(width: 12),
                  // Today's Plan Card
                  Expanded(
                    child: _buildTodaysPlanCard(context, appState),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 4. QUICK ACCESS BUTTONS (Below the main section)
              const Text(
                'QUICK ACCESS',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                  color: AppTheme.silverGray,
                ),
              ),
              const SizedBox(height: 12),
              _buildQuickAccessGrid(context, appState),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Draw Drawer
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: AppTheme.backgroundObsidian,
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: AppTheme.backgroundCard,
              border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1.0)),
            ),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.insights_rounded, color: AppTheme.copperOrange, size: 32),
                  const SizedBox(width: 8),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                      children: [
                        TextSpan(text: 'SINUS ', style: TextStyle(color: AppTheme.copperOrange)),
                        TextSpan(text: 'CORE', style: TextStyle(color: AppTheme.silverGray)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_rounded, color: AppTheme.copperOrange),
            title: const Text('Home Dashboard'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.assignment, color: AppTheme.silverGray),
            title: const Text('GT Mode (Mock Exams)'),
            onTap: () {
              Navigator.pop(context);
              AppStateProvider.of(context).currentIndex = 0;
            },
          ),
          ListTile(
            leading: const Icon(Icons.create, color: AppTheme.copperOrange),
            title: const Text('Create Your Own Test'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, AppTheme.slideRightRoute(const CreateTestScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.bookmark_rounded, color: AppTheme.silverGray),
            title: const Text('Bookmarked Q\'s'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, AppTheme.slideRightRoute(const BookmarksScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.timer_rounded, color: AppTheme.copperOrange),
            title: const Text('Exam Countdown'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, AppTheme.slideRightRoute(const CountdownScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.grid_on_rounded, color: AppTheme.silverGray),
            title: const Text('Subject Heatmap'),
            onTap: () {
              Navigator.pop(context);
              AppStateProvider.of(context).currentIndex = 2; // Profile houses the Heatmap
            },
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'v1.0.0 (Premium)',
              style: TextStyle(color: AppTheme.silverGray.withOpacity(0.5), fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  // 1. PYQ Bank Grid Items
  Widget _buildPYQBankCard(BuildContext context, String title, IconData icon, Color accentColor) {
    return GestureDetector(
      onTap: () {
        // Navigate to Create Test with subject pre-filled or config ready
        final appState = AppStateProvider.of(context);
        appState.selectedSubjects.clear();
        Navigator.push(context, AppTheme.slideRightRoute(CreateTestScreen(preselectedCategory: title)));
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.backgroundCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE2E8F0),
            width: 1.0,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Positioned(
                right: -10,
                bottom: -10,
                child: Icon(
                  icon,
                  size: 64,
                  color: accentColor.withOpacity(0.06),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      color: accentColor,
                      size: 22,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.lightSilver,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 2. PYQ of the Day interactive card
  Widget _buildPYQOfTheDayCard(BuildContext context, AppState appState, var pyq) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppTheme.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.copperOrange.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      pyq.category,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.copperOrange,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    pyq.subject,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.silverGray,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  pyq.isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                  color: pyq.isBookmarked ? AppTheme.copperOrange : AppTheme.silverGray,
                  size: 20,
                ),
                onPressed: () => appState.toggleBookmark(pyq.id),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            pyq.vignette,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppTheme.lightSilver,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          // Options
          ...List.generate(4, (index) {
            final isAnswered = appState.isPYQAnswered;
            final selectedIndex = appState.selectedPYQOptionIndex;
            final correctIndex = pyq.correctOptionIndex;
            
            Color optionColor = const Color(0xFFF8FAFC);
            Color borderOptionColor = const Color(0xFFE2E8F0);
            Widget? suffixIcon;
 
            if (isAnswered) {
              if (index == correctIndex) {
                // Correct Option
                optionColor = AppTheme.correctGreen.withOpacity(0.12);
                borderOptionColor = AppTheme.correctGreen;
                suffixIcon = const Icon(Icons.check_circle_rounded, color: AppTheme.correctGreen, size: 18);
              } else if (index == selectedIndex) {
                // Incorrect Selected
                optionColor = AppTheme.incorrectRed.withOpacity(0.12);
                borderOptionColor = AppTheme.incorrectRed;
                suffixIcon = const Icon(Icons.cancel_rounded, color: AppTheme.incorrectRed, size: 18);
              } else {
                optionColor = const Color(0xFFF1F5F9);
                borderOptionColor = const Color(0xFFE2E8F0);
              }
            }
 
            final optionPrefix = ['A', 'B', 'C', 'D'][index];
 
            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: InkWell(
                onTap: isAnswered ? null : () => appState.answerPYQ(index),
                borderRadius: BorderRadius.circular(10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
                  decoration: BoxDecoration(
                    color: optionColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: borderOptionColor,
                      width: isAnswered && (index == correctIndex || index == selectedIndex) ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: isAnswered && index == correctIndex
                              ? AppTheme.correctGreen
                              : isAnswered && index == selectedIndex
                                  ? AppTheme.incorrectRed
                                  : const Color(0xFFE2E8F0),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          optionPrefix,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isAnswered && (index == correctIndex || index == selectedIndex)
                                ? Colors.white
                                : AppTheme.silverGray,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          pyq.options[index],
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isAnswered && index == correctIndex
                                ? AppTheme.correctGreen
                                : isAnswered && index == selectedIndex
                                    ? AppTheme.incorrectRed
                                    : AppTheme.lightSilver,
                            fontWeight: isAnswered && index == correctIndex
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      if (suffixIcon != null) suffixIcon,
                    ],
                  ),
                ),
              ),
            );
          }),
 
          // Answer explanation panel (revealed smoothly)
          if (appState.isPYQAnswered) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5), // Tint of green/light
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.correctGreen.withOpacity(0.3), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.lightbulb_rounded, color: AppTheme.correctGreen, size: 20),
                      SizedBox(width: 6),
                      Text(
                        'Explanation',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.correctGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pyq.explanation,
                    style: const TextStyle(fontSize: 12, color: AppTheme.lightSilver, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'HIGH-YIELD KEY POINTS:',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.silverGray,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...List.generate(pyq.highYieldFacts.length, (fIndex) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ', style: TextStyle(color: AppTheme.copperOrange, fontWeight: FontWeight.bold)),
                          Expanded(
                            child: Text(
                              pyq.highYieldFacts[fIndex],
                              style: const TextStyle(fontSize: 11, color: AppTheme.silverGray),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => appState.resetPYQ(),
                      icon: const Icon(Icons.refresh_rounded, size: 14, color: AppTheme.copperOrange),
                      label: const Text(
                        'Try Again',
                        style: TextStyle(fontSize: 11, color: AppTheme.copperOrange, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ]
        ],
      ),
    );
  }

  // 3. Today's Plan checklist tracker card
  Widget _buildTodaysPlanCard(BuildContext context, AppState appState) {
    final completed = appState.todayTasks.where((t) => t.isCompleted).length;
    final total = appState.todayTasks.length;
    final progressRatio = total > 0 ? completed / total : 0.0;

    return GestureDetector(
      onTap: () => _showPlanEditorSheet(context, appState),
      child: Container(
        height: 144, // Match fact slider height approximately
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
                const Text(
                  'Today\'s Plan',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.lightSilver,
                    letterSpacing: 0.5,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.silverGray.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '$completed/$total',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.silverGray,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: total == 0
                  ? const Center(
                      child: Text(
                        'No tasks for today. Tap to add!',
                        style: TextStyle(fontSize: 11, color: AppTheme.silverGray),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: appState.todayTasks.take(3).length, // Show up to 3
                      itemBuilder: (context, index) {
                        final task = appState.todayTasks[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6.0),
                          child: Row(
                            children: [
                              Icon(
                                task.isCompleted
                                    ? Icons.check_box_rounded
                                    : Icons.check_box_outline_blank_rounded,
                                color: task.isCompleted ? AppTheme.copperOrange : AppTheme.silverGray,
                                size: 14,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  task.title,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: task.isCompleted ? AppTheme.silverGray : AppTheme.lightSilver,
                                    decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 8),
            // Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progressRatio,
                backgroundColor: const Color(0xFFE2E8F0),
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.copperOrange),
                minHeight: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Bottom Sheet for adding/toggling plan items
  void _showPlanEditorSheet(BuildContext context, AppState appState) {
    final TextEditingController textController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AnimatedPadding(
              padding: MediaQuery.of(context).viewInsets +
                  const EdgeInsets.fromLTRB(16, 16, 16, 24),
              duration: const Duration(milliseconds: 100),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Edit Today\'s Plan',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.lightSilver,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: AppTheme.silverGray),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Add Task Row
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: textController,
                          style: const TextStyle(color: AppTheme.lightSilver, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Enter new task (e.g., Study Pediatrics)',
                            hintStyle: const TextStyle(color: AppTheme.silverGray, fontSize: 13),
                            filled: true,
                            fillColor: const Color(0xFFF1F5F9),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          backgroundColor: AppTheme.copperOrange,
                        ),
                        onPressed: () {
                          if (textController.text.trim().isNotEmpty) {
                            appState.addTask(textController.text);
                            textController.clear();
                            setModalState(() {});
                          }
                        },
                        child: const Icon(Icons.add_rounded, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // List of Tasks
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 250),
                    child: appState.todayTasks.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.0),
                              child: Text(
                                'No tasks created yet.',
                                style: TextStyle(color: AppTheme.silverGray),
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: appState.todayTasks.length,
                            itemBuilder: (context, index) {
                              final task = appState.todayTasks[index];
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: IconButton(
                                  icon: Icon(
                                    task.isCompleted
                                        ? Icons.check_box_rounded
                                        : Icons.check_box_outline_blank_rounded,
                                    color: task.isCompleted ? AppTheme.copperOrange : AppTheme.silverGray,
                                  ),
                                  onPressed: () {
                                    appState.toggleTask(task.id);
                                    setModalState(() {});
                                  },
                                ),
                                title: Text(
                                  task.title,
                                  style: TextStyle(
                                    color: task.isCompleted ? AppTheme.silverGray : AppTheme.lightSilver,
                                    decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                                    fontSize: 13.5,
                                  ),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.incorrectRed, size: 20),
                                  onPressed: () {
                                    appState.deleteTask(task.id);
                                    setModalState(() {});
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 4. Quick Access Buttons Grid
  Widget _buildQuickAccessGrid(BuildContext context, AppState appState) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 2.8,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      children: [
        _buildQuickAccessCard(
          context,
          'CREATE YOUR TEST',
          Icons.edit_note_rounded,
          () => Navigator.push(context, AppTheme.slideRightRoute(const CreateTestScreen())),
        ),
        _buildQuickAccessCard(
          context,
          'BOOKMARKED Q\'s',
          Icons.collections_bookmark_rounded,
          () => Navigator.push(context, AppTheme.slideRightRoute(const BookmarksScreen())),
        ),
        _buildQuickAccessCard(
          context,
          'COUNT DOWN',
          Icons.alarm_on_rounded,
          () => Navigator.push(context, AppTheme.slideRightRoute(const CountdownScreen())),
        ),
        _buildQuickAccessCard(
          context,
          'SUBJECT HEATMAP',
          Icons.insights_rounded,
          () {
            appState.currentIndex = 2; // Nav to Profile which contains heatmap
          },
        ),
      ],
    );
  }

 Widget _buildQuickAccessCard(
    BuildContext context,
    String text,
    IconData icon,
    VoidCallback onTap,
    ) {

  return InkWell(
    borderRadius: BorderRadius.circular(18),
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.backgroundCard,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.15),
            blurRadius: 10,
            offset: const Offset(0,4),
          )
        ],
      ),
      child: Row(
        children: [

          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.copperOrange.withOpacity(.12),
            ),
            child: Icon(
              icon,
              color: AppTheme.copperOrange,
              size: 22,
            ),
          ),

          const SizedBox(width:14),

          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: Colors.black,
              ),
            ),
          ),

          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: AppTheme.silverGray,
          )

        ],
      ),
    ),
  );
}
}

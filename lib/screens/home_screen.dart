import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:neet_app/screens/register_and_sign_in_screens.dart';
import '../state/app_state.dart';
import '../state/state_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_wrapper.dart';
import '../utils/responsive.dart';
import 'create_test_screen.dart';
import 'bookmarks_screen.dart';
import 'countdown_screen.dart';
import 'pyq_bank_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool _hasLoadedHomeData = false;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  Future<void> _loadHomeData() async {
    if (_hasLoadedHomeData) return;
    _hasLoadedHomeData = true;
    final appState = context
        .findAncestorWidgetOfExactType<AppStateProvider>()
        ?.notifier;
    if (appState != null) {
      await appState.fetchHomeData();
      await appState.fetchStreak();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Only reload if not already loaded (e.g., after login)
    if (!_hasLoadedHomeData) {
      _loadHomeData();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final appState = AppStateProvider.of(context);

    return Scaffold(
      // Left Side Drawer for Hamburger Menu
      drawer: _buildDrawer(context),
      // appBar:AppBar(
      //   leading: Builder(
      //      builder: (context) => IconButton(
      //       icon: const Icon(Icons.menu_rounded, size: 28),
      //        onPressed: () => Scaffold.of(context).openDrawer(),
      //         ),
      //          ),
      //           title: Row( mainAxisSize: MainAxisSize.min,
      //            children: [ //Stethoscope/Heartbeat wave icon representing "Sinus" ,
      //            Icon(Icons.insights_rounded,
      //             color: AppTheme.copperOrange, size: 24),
      //             const SizedBox(width: 6),
      //              RichText( text: const TextSpan(
      //               style: TextStyle(fontSize: 20,
      //                fontWeight: FontWeight.bold,
      //                letterSpacing: 0.5),
      //                children: [
      //                  TextSpan(text: 'SINUS ',
      //                  style: TextStyle(color: AppTheme.copperOrange)),
      //                  TextSpan(text: 'CORE',
      //                  style: TextStyle(color: AppTheme.silverGray)),
      //                   ],
      //                   ),
      //                   ),
      //                    ],
      //                     ),
      //                     actions: [ //User Avatar with "Dr. User" badge
      //                      GestureDetector(
      //                       onTap: ()
      //                        { appState.currentIndex = 2;
      //                        //Navigate to Profile
      //                         },
      //                        child: Container( margin: const EdgeInsets.only(right: 12.0),
      //                         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      //                         decoration: BoxDecoration( color: AppTheme.lightCopper,
      //                         borderRadius: BorderRadius.circular(20),
      //                          border: Border.all(color: AppTheme.copperOrange.withOpacity(0.3),
      //                          width: 1), ),
      //                          child:
      //                           Row( children:
      //                           const [ CircleAvatar( radius: 12,
      //                           backgroundColor: AppTheme.copperOrange,
      //                            child: Icon( Icons.person_outline_rounded,
      //                             size: 13, color: Colors.white, ),
      //                              ),
      //                              SizedBox(width: 4),
      //                               Text( 'User',
      //                               style: TextStyle(fontSize: 11,
      //                                fontWeight: FontWeight.bold,
      //                                color: AppTheme.lightSilver),
      //                                ),
      //                                ],
      //                                ),
      //                                 ),
      //                                 ),
      //                                  //Study Streak Icon (bell/streak from sketch)
      //                                   Padding( padding: const EdgeInsets.only(right: 16.0),
      //                                   child: Stack( alignment: Alignment.center,
      //                                    children: [ Icon(Icons.local_fire_department_rounded,
      //                                    color: AppTheme.copperOrange, size: 28),
      //                                    Positioned( right: 0, top: 0,
      //                                    child: Container( padding: const EdgeInsets.all(2),
      //                                     decoration: const BoxDecoration( color: Colors.red,
      //                                     shape: BoxShape.circle,
      //                                     ),
      //                                      constraints: const BoxConstraints(minWidth: 12, minHeight: 12),
      //                                      child: const Text( '5',
      //                                       style: TextStyle(color: Colors.white,

      //                                      fontSize: 8, fontWeight: FontWeight.bold),
      //                                      textAlign: TextAlign.center,
      //                                       ),
      //                                        ),
      //                                         ),
      //                                          ],
      //                                           ),
      //                                            ),
      //                                             ],
      //                                              ),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 70,
        titleSpacing: 12,
        title: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = Responsive.isTablet(context);
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Menu
                Builder(
                  builder: (context) => IconButton(
                    onPressed: () {
                      Scaffold.of(context).openDrawer();
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                    icon: const Icon(
                      Icons.menu_rounded,
                      color: Colors.black87,
                      size: 28,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // User (display only, no navigation)
                if (isTablet)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: _buildUserDisplay(appState),
                  )
                else
                  Flexible(flex: 4, child: _buildUserDisplay(appState)),

                // Spacer to push logo to center
                if (isTablet) const Spacer(flex: 1) else const Spacer(flex: 1),

                // Center Logo
                if (isTablet)
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: Image.asset(
                        "assets/sinuscore_rec.png",
                        height: 48,
                        width: 68,
                        fit: BoxFit.contain,
                      ),
                    ),
                  )
                else
                  Flexible(
                    flex: 2,
                    child: Center(
                      child: Image.asset(
                        "assets/sinuscore_rec.png",
                        height: 48,
                        width: 68,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                // Spacer to push streak to right
                if (isTablet) const Spacer(flex: 1) else const Spacer(flex: 1),

                // Streak
                if (isTablet)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 80),
                    child: _buildStreakDisplay(appState),
                  )
                else
                  Flexible(flex: 2, child: _buildStreakDisplay(appState)),
              ],
            );
          },
        ),
      ),
      body: SafeArea(
        child: ResponsiveWrapper(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 24.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. PYQ BANK SECTION
                _FadeInSlide(
                  index: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PYQ BANK',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: AppTheme.silverGray,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildPYQFeaturedCard(context),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),

                // 3. THOUGHT OF THE DAY
                _FadeInSlide(
                  index: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildThoughtOfTheDayCard(appState),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),

                // 4. QUESTION OF THE DAY
                _FadeInSlide(
                  index: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildQuestionOfTheDayCard(appState),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),

                // 5. TO-DO LIST
                _FadeInSlide(
                  index: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TO-DO LIST',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: AppTheme.silverGray,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildTodaysPlanCard(context, appState),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),

                // 6. QUICK ACCESS
                _FadeInSlide(
                  index: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'QUICK ACCESS',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: AppTheme.silverGray,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildQuickAccessGrid(context, appState),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Drawer
  Widget _buildDrawer(BuildContext context) {
    final appState = AppStateProvider.of(context);
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ================= HEADER =================
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: AppTheme.lightCopper,
                      child: Icon(
                        Icons.person,
                        size: 32,
                        color: AppTheme.copperOrange,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appState.registerName.isNotEmpty
                                ? "Dr. ${appState.registerName}"
                                : "Dr. Student",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 3),

                          Text(
                            appState.registerMedicalCollege.isNotEmpty
                                ? appState.registerMedicalCollege
                                : "MBBS Final Year",
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // ================= MENU =================
              const SizedBox(height: 12),

              // 2. Settings
              ListTile(
                leading: const Icon(
                  Icons.settings_outlined,
                  color: AppTheme.copperOrange,
                ),
                title: const Text('Settings'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
              ),

              // 3. Plan Validity
              ListTile(
                leading: const Icon(
                  Icons.calendar_today_outlined,
                  color: AppTheme.copperOrange,
                ),
                title: const Text('Plan Validity'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Plan Validity coming soon')),
                  );
                },
              ),

              // 4. Buy Plan
              ListTile(
                leading: const Icon(
                  Icons.shopping_cart_outlined,
                  color: AppTheme.copperOrange,
                ),
                title: const Text('Buy Plan'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Buy Plan coming soon')),
                  );
                },
              ),

              // 5. FAQ
              ListTile(
                leading: const Icon(
                  Icons.help_outline,
                  color: AppTheme.copperOrange,
                ),
                title: const Text('FAQ'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('FAQ coming soon')),
                  );
                },
              ),

              // 6. Contact Us
              ListTile(
                leading: const Icon(
                  Icons.contact_support_outlined,
                  color: AppTheme.copperOrange,
                ),
                title: const Text('Contact Us'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Contact Us coming soon')),
                  );
                },
              ),

              // 7. About Us
              ListTile(
                leading: const Icon(
                  Icons.info_outline,
                  color: AppTheme.copperOrange,
                ),
                title: const Text('About Us'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('About Us coming soon')),
                  );
                },
              ),

              // 8. Rate Us
              ListTile(
                leading: const Icon(
                  Icons.star_outline,
                  color: AppTheme.copperOrange,
                ),
                title: const Text('Rate Us'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Rate Us coming soon')),
                  );
                },
              ),

              // 9. Follow Us
              ListTile(
                leading: const Icon(
                  Icons.people_outline,
                  color: AppTheme.copperOrange,
                ),
                title: const Text('Follow Us'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Follow Us coming soon')),
                  );
                },
              ),

              // 10. Subscribe Us
              ListTile(
                leading: const Icon(
                  Icons.notifications_outlined,
                  color: AppTheme.copperOrange,
                ),
                title: const Text('Subscribe Us'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Subscribe Us coming soon')),
                  );
                },
              ),

              // 11. Join Community
              ListTile(
                leading: const Icon(
                  Icons.group_outlined,
                  color: AppTheme.copperOrange,
                ),
                title: const Text('Join Community'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Join Community coming soon')),
                  );
                },
              ),

              // 12. Terms & Conditions (T&C)
              ListTile(
                leading: const Icon(
                  Icons.description_outlined,
                  color: AppTheme.copperOrange,
                ),
                title: const Text('Terms & Conditions'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Terms & Conditions coming soon'),
                    ),
                  );
                },
              ),

              // 13. Share App
              ListTile(
                leading: const Icon(
                  Icons.share_outlined,
                  color: AppTheme.copperOrange,
                ),
                title: const Text('Share App'),
                onTap: () async {
                  Navigator.pop(context);
                  try {
                    await Share.share(
                      'Check out Sinus Core Medical Prep - Your NEET PG preparation companion!',
                      subject: 'Sinus Core Medical Prep',
                    );
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Sharing not available: $e')),
                      );
                    }
                  }
                },
              ),

              const SizedBox(height: 16),

              const Text(
                "Version 1.0.0",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // Helper: User display widget for top bar
  Widget _buildUserDisplay(AppState appState) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: AppTheme.copperOrange.withOpacity(0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppTheme.copperOrange, AppTheme.bronzeCopper],
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              appState.registerName.isNotEmpty
                  ? "Dr. ${appState.registerName}"
                  : "Dr. User",
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xff2E2E2E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper: Streak display widget for top bar
  Widget _buildStreakDisplay(AppState appState) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xffFFF3E0),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department,
            color: AppTheme.copperOrange,
            size: 23,
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              "${appState.currentStreak}",
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPYQFeaturedCard(BuildContext context) {
    final exams = [
      {'title': 'NEET PG', 'color': AppTheme.copperOrange},
      {'title': 'INI-CET', 'color': AppTheme.bronzeCopper},
      {'title': 'FMGE', 'color': AppTheme.silverGray},
      {'title': 'UPSC CMS', 'color': const Color(0xFF708090)},
    ];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.copperOrange,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.copperOrange.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
        gradient: LinearGradient(
          colors: [AppTheme.copperOrange, AppTheme.bronzeCopper],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 120,
              color: Colors.white.withOpacity(0.1),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Master Previous Years',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Practice authentic past questions for top medical exams.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.9),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isTablet = Responsive.isTablet(context);
                    final crossAxisCount = isTablet ? 4 : 2;
                    final childAspectRatio = isTablet ? 2.8 : 2.5;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: childAspectRatio,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: exams.length,
                      itemBuilder: (context, index) {
                        final exam = exams[index];
                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              AppTheme.slideRightRoute(
                                PyqBankScreen(
                                  initialExamName: exam['title'] as String,
                                ),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    exam['title'] as String,
                                    style: TextStyle(
                                      fontSize: isTablet ? 14 : 13,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF2E2E2E),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 2. Bookmark Questions Section for Home Screen
  Widget _buildHomeBookmarksSection(AppState appState) {
    if (appState.isLoadingHomeBookmarks) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: CircularProgressIndicator(color: AppTheme.copperOrange),
        ),
      );
    }

    if (appState.homeBookmarks.isEmpty) {
      return Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.bookmark_border_rounded,
                  size: 48,
                  color: AppTheme.silverGray.withOpacity(0.3),
                ),
                const SizedBox(height: 12),
                Text(
                  'No Bookmarked Questions',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.silverGray,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Questions you bookmark during tests will appear here for quick revision.',
                  style: TextStyle(fontSize: 12, color: AppTheme.silverGray),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final List<Widget> bookmarkWidgets = [];
    for (int i = 0; i < appState.homeBookmarks.length; i++) {
      final q = appState.homeBookmarks[i];
      bookmarkWidgets.add(_buildHomeBookmarkCard(q, i + 1));
      if (i < appState.homeBookmarks.length - 1) {
        bookmarkWidgets.add(const SizedBox(height: 12));
      }
    }

    return Column(children: bookmarkWidgets);
  }

  Widget _buildHomeBookmarkCard(Map<String, dynamic> q, int index) {
    final questionText = q['question'] as String? ?? '';
    final yourAnswer = q['your_answer'] as String?;
    final correctAnswer = q['correct_answer'] as String?;
    final answerStatus = q['answer_status'] as String? ?? 'UNANSWERED';
    final explanation = q['explanation'] as String? ?? '';
    final subject = q['subject'] as String? ?? 'Unknown';
    final chapter = q['chapter'] as String? ?? '';
    final topic = q['topic'] as String? ?? '';
    final options = q['options'] as Map<String, dynamic>? ?? {};
    final isGuess = q['is_guess'] == true;
    final isBookmarked = q['is_bookmarked'] == true;
    final examTitle = q['exam_title'] as String? ?? '';

    Color statusColor;
    IconData statusIcon;
    String statusLabel;
    switch (answerStatus) {
      case 'CORRECT':
        statusColor = AppTheme.correctGreen;
        statusIcon = Icons.check_circle_rounded;
        statusLabel = 'Correct';
        break;
      case 'WRONG':
        statusColor = AppTheme.incorrectRed;
        statusIcon = Icons.cancel_rounded;
        statusLabel = 'Wrong';
        break;
      default:
        statusColor = AppTheme.metallicGray;
        statusIcon = Icons.help_outline_rounded;
        statusLabel = 'Skipped';
    }

    // Build chapter/topic widgets
    final List<Widget> chapterTopicWidgets = [];
    if (chapter.isNotEmpty) {
      chapterTopicWidgets.add(const SizedBox(height: 4));
      chapterTopicWidgets.add(
        Text(
          'Chapter: $chapter',
          style: const TextStyle(fontSize: 11, color: AppTheme.silverGray),
        ),
      );
    }
    if (topic.isNotEmpty) {
      chapterTopicWidgets.add(const SizedBox(height: 4));
      chapterTopicWidgets.add(
        Text(
          'Topic: $topic',
          style: const TextStyle(fontSize: 11, color: AppTheme.silverGray),
        ),
      );
    }

    // Build options widgets
    final List<Widget> optionsWidgets = [];
    for (final opt in ['A', 'B', 'C', 'D']) {
      final optText = options[opt] ?? '';
      final isOptionCorrect = opt == correctAnswer;
      final isOptionSelected = opt == yourAnswer;

      Color tileBorder = Colors.transparent;
      Color textClr = AppTheme.lightSilver;

      if (isOptionCorrect) {
        tileBorder = AppTheme.correctGreen;
        textClr = AppTheme.correctGreen;
      } else if (isOptionSelected) {
        tileBorder = AppTheme.incorrectRed;
        textClr = AppTheme.incorrectRed;
      }

      optionsWidgets.add(
        Container(
          padding: const EdgeInsets.all(10),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: (isOptionCorrect || isOptionSelected)
                ? tileBorder.withOpacity(0.08)
                : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: tileBorder != Colors.transparent
                  ? tileBorder
                  : const Color(0xFFE2E8F0),
              width: tileBorder != Colors.transparent ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: tileBorder != Colors.transparent
                      ? tileBorder
                      : const Color(0xFFE2E8F0),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  opt,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: tileBorder != Colors.transparent
                        ? Colors.white
                        : AppTheme.silverGray,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  optText,
                  style: TextStyle(
                    fontSize: 13,
                    color: textClr != AppTheme.lightSilver
                        ? textClr
                        : AppTheme.lightSilver,
                    fontWeight: tileBorder != Colors.transparent
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.copperOrange.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isBookmarked
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
            color: AppTheme.copperOrange,
            size: 20,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                'Q$index',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            if (isGuess)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'Guess',
                  style: TextStyle(
                    color: Colors.purple,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: Text(
            subject,
            style: const TextStyle(fontSize: 11, color: AppTheme.silverGray),
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question
                Text(
                  questionText,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.lightSilver,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                // Answer status
                Row(
                  children: [
                    Icon(statusIcon, color: statusColor, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Subject: $subject',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.silverGray,
                      ),
                    ),
                  ],
                ),
                ...chapterTopicWidgets,
                const SizedBox(height: 12),
                // Options review
                ...optionsWidgets,
                const SizedBox(height: 12),
                // Explanation
                if (explanation.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFD1FAE5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'EXPLANATION:',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.copperOrange,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          explanation,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.silverGray,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                // Exam info
                if (examTitle.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'From: $examTitle',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.silverGray,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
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
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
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
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.checklist_rounded,
                        color: AppTheme.copperOrange,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Daily Goals',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.copperOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$completed/$total',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.copperOrange,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Progress Bar
            LayoutBuilder(
              builder: (context, constraints) {
                final availableWidth = constraints.maxWidth;
                return Stack(
                  children: [
                    Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      height: 6,
                      width: total > 0 ? availableWidth * progressRatio : 0,
                      decoration: BoxDecoration(
                        color: AppTheme.copperOrange,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            // Percentage Category Indicator
            _buildProgressCategory(progressRatio),
            const SizedBox(height: 16),
            total == 0
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: Column(
                      children: const [
                        Icon(
                          Icons.add_task_rounded,
                          color: AppTheme.silverGray,
                          size: 32,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'No tasks for today. Tap to add!',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.silverGray,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: appState.todayTasks.take(3).map((task) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: task.isCompleted
                                    ? AppTheme.copperOrange
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: task.isCompleted
                                      ? AppTheme.copperOrange
                                      : const Color(0xFFCBD5E1),
                                  width: 2,
                                ),
                              ),
                              child: task.isCompleted
                                  ? const Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 14,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                task.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: task.isCompleted
                                      ? const Color(0xFF94A3B8)
                                      : const Color(0xFF334155),
                                  decoration: task.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                  fontWeight: task.isCompleted
                                      ? FontWeight.normal
                                      : FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ],
        ),
      ),
    );
  }

  /// Builds the progress category indicator (Above 75%, 50-75%, 25-50%, 0-25%)
  Widget _buildProgressCategory(double progressRatio) {
    final percentage = (progressRatio * 100).round();
    String category;
    Color color;
    IconData icon;

    if (percentage >= 75) {
      category = 'Above 75%';
      color = AppTheme.correctGreen;
      icon = Icons.trending_up_rounded;
    } else if (percentage >= 50) {
      category = '50% - 75%';
      color = AppTheme.copperOrange;
      icon = Icons.trending_flat_rounded;
    } else if (percentage >= 25) {
      category = '25% - 50%';
      color = Colors.amber.shade700;
      icon = Icons.trending_up_rounded;
    } else {
      category = '0% - 25%';
      color = AppTheme.incorrectRed;
      icon = Icons.trending_down_rounded;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            'Progress: $category',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$percentage%',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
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
              padding:
                  MediaQuery.of(context).viewInsets +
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
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppTheme.silverGray,
                        ),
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
                          style: const TextStyle(
                            color: AppTheme.lightSilver,
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Enter new task (e.g., Study Pediatrics)',
                            hintStyle: const TextStyle(
                              color: AppTheme.silverGray,
                              fontSize: 13,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF1F5F9),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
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
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          backgroundColor: AppTheme.copperOrange,
                        ),
                        onPressed: () {
                          if (textController.text.trim().isNotEmpty) {
                            appState.addTask(textController.text);
                            textController.clear();
                            setModalState(() {});
                          }
                        },
                        child: const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                        ),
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
                                    color: task.isCompleted
                                        ? AppTheme.copperOrange
                                        : AppTheme.silverGray,
                                  ),
                                  onPressed: () {
                                    appState.toggleTask(task.id);
                                    setModalState(() {});
                                  },
                                ),
                                title: Text(
                                  task.title,
                                  style: TextStyle(
                                    color: task.isCompleted
                                        ? AppTheme.silverGray
                                        : AppTheme.lightSilver,
                                    decoration: task.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                    fontSize: 13.5,
                                  ),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: AppTheme.incorrectRed,
                                    size: 20,
                                  ),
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

  // 4. Quick Access Layout
  Widget _buildQuickAccessGrid(BuildContext context, AppState appState) {
    return Column(
      children: [
        _buildQuickAccessBanner(
          context,
          'Create Custom Test',
          'Tailor exams perfectly to your needs',
          Icons.edit_note_rounded,
          AppTheme.copperOrange,
          () => Navigator.push(
            context,
            AppTheme.slideRightRoute(const CreateTestScreen()),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _buildQuickAccessSquare(
                context,
                'Bookmarks',
                'Saved Q\'s',
                Icons.collections_bookmark_rounded,
                const Color(0xFF3B82F6),
                () => Navigator.push(
                  context,
                  AppTheme.slideRightRoute(const BookmarksScreen()),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildQuickAccessSquare(
                context,
                'Countdown',
                'Target Dates',
                Icons.timer_rounded,
                const Color(0xFF10B981),
                () => Navigator.push(
                  context,
                  AppTheme.slideRightRoute(const CountdownScreen()),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _buildQuickAccessBanner(
          context,
          'Subject Heatmap',
          'Identify strengths and weaknesses',
          Icons.grid_on_rounded,
          const Color(0xFF8B5CF6),
          () {
            appState.currentIndex = 2; // Nav to Profile which contains heatmap
          },
        ),
      ],
    );
  }

  Widget _buildQuickAccessBanner(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_rounded,
              size: 20,
              color: color.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAccessSquare(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThoughtOfTheDayCard(AppState appState) {
    // Parse thought of the day content with support for multiple content types
    // NOTE: Current API only provides text content. Video, Question, and Image types
    // require backend/API support for additional fields (video_url, question_data, image_url, content_type).
    final thoughtContent = _parseThoughtOfTheDayContent(appState);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF9D4D), Color(0xFFFF9D4D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              Icons.format_quote_rounded,
              size: 120,
              color: AppTheme.copperOrange.withOpacity(0.15),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Color(0xffe87f24),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'THOUGHT OF THE DAY',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Render content based on type
              _buildThoughtContent(thoughtContent),
            ],
          ),
        ],
      ),
    );
  }

  /// Parse thought of the day content supporting multiple content types.
  /// Current API only provides text. Other types require backend support.
  _ThoughtOfTheDayContent _parseThoughtOfTheDayContent(AppState appState) {
    final rawThought = appState.thoughtOfTheDay?.trim();
    final List<String> fallbackThoughts = [
      "Wherever the art of Medicine is loved, there is also a love of Humanity. — Hippocrates",
      "The good physician treats the disease; the great physician treats the patient who has the disease. — William Osler",
      "Medicines cure diseases, but only doctors can cure patients. — Carl Jung",
      "To cure sometimes, to relieve often, to comfort always. — Edward Livingston Trudeau",
      "Only the healing art enables one to make a name for oneself and at the same time be useful to others. — Sandor Ferenczi",
      "In nothing do we approach closer to the gods than in giving health to men. — Cicero",
    ];
    final fallback =
        fallbackThoughts[DateTime.now().day % fallbackThoughts.length];

    // Check if we have structured content from API (future support)
    // For now, API only returns a simple string in thoughtOfTheDay
    final raw = (rawThought != null && rawThought.isNotEmpty)
        ? rawThought
        : fallback;

    // Try to parse as structured content (for future API support)
    // Expected format: {"type": "text|video|question|image", "content": "...", "metadata": {...}}
    // Current API returns plain string, so we treat it as text type
    return _ThoughtOfTheDayContent(
      type: _ThoughtContentType.text,
      textContent: raw,
      videoUrl: null,
      questionData: null,
      imageUrl: null,
      metadata: {},
    );
  }

  /// Build thought content widget based on content type
  Widget _buildThoughtContent(_ThoughtOfTheDayContent content) {
    switch (content.type) {
      case _ThoughtContentType.text:
        return _buildTextThought(content);
      case _ThoughtContentType.video:
        return _buildVideoThought(content);
      case _ThoughtContentType.question:
        return _buildQuestionThought(content);
      case _ThoughtContentType.image:
        return _buildImageThought(content);
    }
  }

  /// Build text-based thought (current implementation)
  Widget _buildTextThought(_ThoughtOfTheDayContent content) {
    final splitThought = content.textContent!.split(' — ');
    final quote = splitThought[0];
    final author = splitThought.length > 1 ? splitThought[1] : '';

    final List<Widget> children = [
      Text(
        '"$quote"',
        style: const TextStyle(
          fontSize: 16,
          color: Colors.white,
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.w500,
          height: 1.5,
        ),
      ),
    ];

    if (author.isNotEmpty) {
      children.add(const SizedBox(height: 20));
      children.add(
        Row(
          children: [
            Container(width: 30, height: 2, color: AppTheme.copperOrange),
            const SizedBox(width: 12),
            Text(
              author,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.white.withOpacity(0.8),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  /// Build video-based thought (requires backend support for video_url field)
  Widget _buildVideoThought(_ThoughtOfTheDayContent content) {
    final List<Widget> children = [];

    final hasVideo = content.videoUrl != null && content.videoUrl!.isNotEmpty;

    if (hasVideo) {
      children.add(
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              color: Colors.black.withOpacity(0.3),
              child: Center(
                child: Icon(
                  Icons.play_circle_fill_rounded,
                  size: 64,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      children.add(
        _buildUnsupportedContentNotice(
          'Video content requires backend support for video_url field',
        ),
      );
    }

    final hasText =
        content.textContent != null && content.textContent!.isNotEmpty;
    if (hasText) {
      children.add(const SizedBox(height: 16));
      children.add(
        Text(
          '"${content.textContent}"',
          style: const TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  /// Build question-based thought (requires backend support for question_data field)
  Widget _buildQuestionThought(_ThoughtOfTheDayContent content) {
    final List<Widget> children = [];

    if (content.questionData != null) {
      // TODO: Render question content when backend provides question_data
      children.add(
        _buildUnsupportedContentNotice(
          'Question content requires backend support for question_data field',
        ),
      );
    } else {
      children.add(
        _buildUnsupportedContentNotice(
          'Question content requires backend support for question_data field',
        ),
      );
    }

    if (content.textContent != null && content.textContent!.isNotEmpty) {
      children.add(const SizedBox(height: 16));
      children.add(
        Text(
          '"${content.textContent}"',
          style: const TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  /// Build image-based thought (requires backend support for image_url field)
  Widget _buildImageThought(_ThoughtOfTheDayContent content) {
    final List<Widget> children = [];

    if (content.imageUrl != null && content.imageUrl!.isNotEmpty) {
      children.add(
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            content.imageUrl!,
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              height: 200,
              color: Colors.black.withOpacity(0.2),
              child: const Icon(
                Icons.broken_image,
                color: Colors.white,
                size: 48,
              ),
            ),
          ),
        ),
      );
    } else {
      children.add(
        _buildUnsupportedContentNotice(
          'Image content requires backend support for image_url field',
        ),
      );
    }

    if (content.textContent != null && content.textContent!.isNotEmpty) {
      children.add(const SizedBox(height: 16));
      children.add(
        Text(
          '"${content.textContent}"',
          style: const TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  /// Build notice for unsupported content types
  Widget _buildUnsupportedContentNotice(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: Colors.white.withOpacity(0.8),
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.9),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build QOD refresh timer showing time until next refresh
  Widget _buildQodRefreshTimer(AppState appState) {
    final fetchedAt = appState.questionOfTheDayFetchedAt;
    if (fetchedAt == null) {
      return const SizedBox.shrink();
    }

    final now = DateTime.now();
    final expiry = fetchedAt.add(const Duration(hours: 24));
    final remaining = expiry.difference(now);

    if (remaining.isNegative) {
      return const SizedBox.shrink();
    }

    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;

    String timeText;
    if (hours > 0) {
      timeText = '${hours}h ${minutes}m';
    } else {
      timeText = '${minutes}m';
    }

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule_rounded, size: 14, color: AppTheme.silverGray),
          const SizedBox(width: 6),
          Text(
            'Refreshes in $timeText',
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.silverGray,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // 4. QUESTION OF THE DAY CARD
  Widget _buildQuestionOfTheDayCard(AppState appState) {
    final qotd = appState.questionOfTheDay;
    final hasQuestion = qotd != null && qotd.isNotEmpty;

    if (!hasQuestion) {
      return const SizedBox.shrink();
    }

    final questionText = qotd['question'] as String? ?? '';
    final questionSubject = qotd['subject'] as String? ?? '';
    final questionChapter = qotd['chapter'] as String? ?? '';
    final questionTopic = qotd['topic'] as String? ?? '';
    final questionOptions = qotd['options'] as Map<String, dynamic>? ?? {};
    final correctAnswer = qotd['correct_answer'] as String? ?? '';
    final questionExplanation = qotd['explanation'] as String? ?? '';
    final questionImage = qotd['question_image'] as String? ?? '';
    final questionAnswerImage = qotd['answer_image'] as String? ?? '';
    final explanationBlocks =
        (qotd['explanation_blocks'] as List<dynamic>?)
            ?.whereType<Map>()
            .map((b) => Map<String, dynamic>.from(b))
            .toList() ??
        [];

    final selectedAnswer = appState.questionOfTheDaySelectedAnswer;
    final isAnswered = appState.isQuestionOfTheDayAnswered;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.copperOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'QUESTION OF THE DAY',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.copperOrange,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(
                    appState.isQuestionOfTheDayBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: appState.isQuestionOfTheDayBookmarked
                        ? AppTheme.copperOrange
                        : Colors.white,
                    size: 20,
                  ),
                  onPressed: () => appState.toggleQuestionOfTheDayBookmark(),
                  tooltip: appState.isQuestionOfTheDayBookmarked
                      ? 'Remove bookmark'
                      : 'Bookmark this question',
                ),
              ],
            ),
          ),

          // QOD Refresh Timer
          _buildQodRefreshTimer(appState),

          const SizedBox(height: 16),

          if (questionImage.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                questionImage,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 180,
                  color: const Color(0xFFF1F5F9),
                  child: const Icon(
                    Icons.broken_image,
                    color: AppTheme.silverGray,
                    size: 40,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          Text(
            questionText,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF1E293B),
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),

          if (questionSubject.isNotEmpty ||
              questionChapter.isNotEmpty ||
              questionTopic.isNotEmpty) ...[
            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (questionSubject.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.copperOrange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Subject: $questionSubject',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.copperOrange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                if (questionChapter.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Chapter: $questionChapter',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF3B82F6),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                if (questionTopic.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Topic: $questionTopic',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF10B981),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ],

          const SizedBox(height: 16),

          // ============================
          // QUESTION OPTIONS
          // ============================
          if (questionOptions.isNotEmpty) ...[
            for (final opt in ['A', 'B', 'C', 'D'])
              if (questionOptions[opt] != null &&
                  questionOptions[opt]!.toString().isNotEmpty)
                InkWell(
                  onTap: isAnswered
                      ? null
                      : () {
                          appState.answerQuestionOfTheDay(opt);
                        },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: !isAnswered
                          ? const Color(0xFFF8FAFC)
                          : opt == correctAnswer
                          ? AppTheme.correctGreen.withOpacity(0.08)
                          : opt == selectedAnswer
                          ? Colors.red.withOpacity(0.08)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: !isAnswered
                            ? const Color(0xFFE2E8F0)
                            : opt == correctAnswer
                            ? AppTheme.correctGreen.withOpacity(0.5)
                            : opt == selectedAnswer
                            ? Colors.red.withOpacity(0.5)
                            : const Color(0xFFE2E8F0),
                        width:
                            isAnswered &&
                                (opt == correctAnswer || opt == selectedAnswer)
                            ? 2
                            : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: !isAnswered
                                ? const Color(0xFFE2E8F0)
                                : opt == correctAnswer
                                ? AppTheme.correctGreen
                                : opt == selectedAnswer
                                ? Colors.red
                                : const Color(0xFFE2E8F0),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            opt,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color:
                                  isAnswered &&
                                      (opt == correctAnswer ||
                                          opt == selectedAnswer)
                                  ? Colors.white
                                  : AppTheme.silverGray,
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            questionOptions[opt]!.toString(),
                            style: TextStyle(
                              fontSize: 13,
                              color: !isAnswered
                                  ? const Color(0xFF334155)
                                  : opt == correctAnswer
                                  ? AppTheme.correctGreen
                                  : opt == selectedAnswer
                                  ? Colors.red
                                  : const Color(0xFF334155),
                              fontWeight:
                                  isAnswered &&
                                      (opt == correctAnswer ||
                                          opt == selectedAnswer)
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ),

                        // Correct answer icon
                        if (isAnswered && opt == correctAnswer) ...[
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppTheme.correctGreen,
                            size: 20,
                          ),
                        ],

                        // Wrong selected answer icon
                        if (isAnswered &&
                            opt == selectedAnswer &&
                            opt != correctAnswer) ...[
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.cancel_rounded,
                            color: Colors.red,
                            size: 20,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
          ],

          // ============================
          // EXPLANATION - ONLY AFTER ANSWER
          // ============================
          if (isAnswered &&
              (questionExplanation.isNotEmpty ||
                  questionAnswerImage.isNotEmpty ||
                  explanationBlocks.isNotEmpty)) ...[
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFD1FAE5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'EXPLANATION:',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.copperOrange,
                      letterSpacing: 0.5,
                    ),
                  ),

                  const SizedBox(height: 6),

                  if (questionAnswerImage.isNotEmpty) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        questionAnswerImage,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 180,
                          color: const Color(0xFFF1F5F9),
                          child: const Icon(
                            Icons.broken_image,
                            color: AppTheme.silverGray,
                            size: 40,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],

                  if (questionExplanation.isNotEmpty) ...[
                    Text(
                      questionExplanation,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF334155),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],

                  ...explanationBlocks.map((block) {
                    final blockType = block['type']?.toString() ?? '';
                    final blockText = block['text']?.toString() ?? '';
                    final blockImage = block['image'] as String? ?? '';
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (blockText.isNotEmpty) ...[
                          Text(
                            blockText,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF334155),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (blockImage.isNotEmpty) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              blockImage,
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    height: 180,
                                    color: const Color(0xFFF1F5F9),
                                    child: const Icon(
                                      Icons.broken_image,
                                      color: AppTheme.silverGray,
                                      size: 40,
                                    ),
                                  ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    );
                  }),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FadeInSlide extends StatelessWidget {
  final Widget child;
  final int index;

  const _FadeInSlide({required this.child, this.index = 0});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (index * 100)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: child,
    );
  }

  void _showAuthPrompt(BuildContext context, String target) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Login Required', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.lock_rounded,
              color: AppTheme.copperOrange,
              size: 54,
            ),
            const SizedBox(height: 16),
            const Text(
              'Please login or register to continue.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              OnboardingWizardScreen(targetDestination: target),
                        ),
                      );
                    },
                    child: const Text('LOGIN'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.copperOrange,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              OnboardingWizardScreen(targetDestination: target),
                        ),
                      );
                    },
                    child: const Text('REGISTER'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerTile(
    IconData icon,
    String title,
    VoidCallback onTap, {
    Color color = Colors.black87,
  }) {
    return ListTile(
      dense: true,
      visualDensity: const VisualDensity(vertical: -2),
      leading: Icon(
        icon,
        color: color == Colors.red ? Colors.red : AppTheme.copperOrange,
        size: 22,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
      onTap: onTap,
    );
  }
}

/// Enum for Thought of the Day content types
/// NOTE: Current API only supports text. Video, Question, and Image types
/// require backend support for additional fields (video_url, question_data, image_url, content_type).
enum _ThoughtContentType { text, video, question, image }

/// Model for Thought of the Day content supporting multiple content types
/// Current API only provides text content. Other types require backend support.
class _ThoughtOfTheDayContent {
  final _ThoughtContentType type;
  final String? textContent;
  final String? videoUrl;
  final Map<String, dynamic>? questionData;
  final String? imageUrl;
  final Map<String, dynamic> metadata;

  _ThoughtOfTheDayContent({
    required this.type,
    this.textContent,
    this.videoUrl,
    this.questionData,
    this.imageUrl,
    this.metadata = const {},
  });
}

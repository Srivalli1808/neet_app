import 'package:flutter/material.dart';
import '../models/question.dart';
import '../models/task_item.dart';

class AppState extends ChangeNotifier {
  // Navigation State: 0 -> GT Mode, 1 -> Home, 2 -> Profile
  int _currentIndex = 1;
  int get currentIndex => _currentIndex;

  set currentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  // Onboarding & Payment State
  bool _isRegistered = false;
  bool get isRegistered => _isRegistered;
  
  bool _isPhoneVerified = false;
  bool get isPhoneVerified => _isPhoneVerified;

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  bool _isMedicalIdUploaded = false;
  bool get isMedicalIdUploaded => _isMedicalIdUploaded;

  String _medicalIdVerificationStatus = 'none'; // 'none', 'pending', 'approved', 'rejected'
  String get medicalIdVerificationStatus => _medicalIdVerificationStatus;

  bool _isSubscriptionPaid = false;
  bool get isSubscriptionPaid => _isSubscriptionPaid;

  String _activePlan = '';
  String get activePlan => _activePlan;

  void registerUser(String name, String email, String phone, String password) {
    _isRegistered = true;
    notifyListeners();
  }

  void verifyPhone() {
    _isPhoneVerified = true;
    notifyListeners();
  }

  void loginUser() {
    _isLoggedIn = true;
    notifyListeners();
  }

  void uploadMedicalId() {
    _isMedicalIdUploaded = true;
    _medicalIdVerificationStatus = 'pending';
    notifyListeners();
  }

  void setMedicalIdStatus(String status) {
    _medicalIdVerificationStatus = status;
    notifyListeners();
  }

  void choosePlanAndPay(String plan) {
    _activePlan = plan;
    _isSubscriptionPaid = true;
    notifyListeners();
  }

  void resetOnboarding() {
    _isRegistered = false;
    _isPhoneVerified = false;
    _isLoggedIn = false;
    _isMedicalIdUploaded = false;
    _medicalIdVerificationStatus = 'none';
    _isSubscriptionPaid = false;
    _activePlan = '';
    notifyListeners();
  }

  void logout() {
    resetOnboarding();
    _currentIndex = 1;
    notifyListeners();
  }

  // Start exam with custom list of questions
  void startCustomQuestionTest(List<Question> customList, int durationMins) {
    _activeTestQuestions = List.from(customList);
    _activeTestCurrentIndex = 0;
    _activeTestAnswers.clear();
    // Reset review status for the new subtest questions so they start fresh
    for (var q in _activeTestQuestions) {
      q.isMarkedForReview = false;
    }
    _activeTestSecondsRemaining = durationMins * 60;
    _isActiveTestRunning = true;
    notifyListeners();
  }

  // Today's Plan Checklist
  final List<TaskItem> _todayTasks = [
    TaskItem(id: '1', title: 'Solve PYQ of the Day', isCompleted: false),
    TaskItem(id: '2', title: 'Review Anatomy high-yield cards', isCompleted: true),
    TaskItem(id: '3', title: 'Practice 20 Pathology clinical vignettes', isCompleted: false),
    TaskItem(id: '4', title: 'Take INICET Mini Mock GT', isCompleted: false),
  ];
  List<TaskItem> get todayTasks => _todayTasks;

  void toggleTask(String id) {
    final index = _todayTasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      _todayTasks[index].isCompleted = !_todayTasks[index].isCompleted;
      // Also log study activity when a task is completed!
      if (_todayTasks[index].isCompleted) {
        incrementDailyActivity();
      }
      notifyListeners();
    }
  }

  void addTask(String title) {
    if (title.trim().isNotEmpty) {
      _todayTasks.add(TaskItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title.trim(),
        isCompleted: false,
      ));
      notifyListeners();
    }
  }

  void deleteTask(String id) {
    _todayTasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }

  // Countdown Timers for Medical Exams
  final List<Map<String, dynamic>> _examCountdowns = [
    {
      'name': 'NEET PG 2026',
      'date': DateTime(2026, 11, 23),
      'color': const Color(0xFFCD7F32), // Bronze/Copper
      'totalDays': 200,
    },
    {
      'name': 'INI-CET Nov 2026',
      'date': DateTime(2026, 11, 8),
      'color': const Color(0xFF8E9AA6), // Silver
      'totalDays': 180,
    },
    {
      'name': 'FMGE Dec 2026',
      'date': DateTime(2026, 12, 18),
      'color': const Color(0xFFC56C36), // Deep Copper
      'totalDays': 220,
    },
    {
      'name': 'UPSC CMS 2026',
      'date': DateTime(2026, 10, 11),
      'color': const Color(0xFF708090), // Slate Silver
      'totalDays': 150,
    },
  ];
  List<Map<String, dynamic>> get examCountdowns => _examCountdowns;

  void addExamCountdown(String name, DateTime date, Color color) {
    final now = DateTime.now();
    final diffDays = date.difference(now).inDays;
    _examCountdowns.add({
      'name': name,
      'date': date,
      'color': color,
      'totalDays': diffDays.clamp(1, 365),
    });
    notifyListeners();
  }

  // Study Activity Log (for Heatmap)
  // Date format: YYYY-MM-DD
  final Map<String, int> _studyActivity = {};
  Map<String, int> get studyActivity => _studyActivity;

  void incrementDailyActivity([String? dateStr]) {
    final targetDate = dateStr ?? _getTodayDateString();
    _studyActivity[targetDate] = (_studyActivity[targetDate] ?? 0) + 1;
    notifyListeners();
  }

  String _getTodayDateString() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  // Populate mock historical heatmap data to look beautiful immediately
  void _initializeMockHeatmap() {
    final now = DateTime.now();
    // Fill the last 90 days with randomized study activity
    for (int i = 0; i < 90; i++) {
      final date = now.subtract(Duration(days: i));
      final dateKey = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      
      // Generate some visual patterns (weekly trends, resting on Sundays)
      if (date.weekday == DateTime.sunday) {
        if (i % 3 == 0) _studyActivity[dateKey] = 1;
      } else {
        // Random study volumes: 0 to 5 tasks solved
        final vol = (i * 7 + 3) % 6; // pseudo-random but deterministic
        if (vol > 0) {
          _studyActivity[dateKey] = vol;
        }
      }
    }
  }

  // Question Database
  final List<Question> _questions = [];
  List<Question> get questions => _questions;
  List<Question> get bookmarkedQuestions => _questions.where((q) => q.isBookmarked).toList();

  // PYQ of the Day State
  int? _selectedPYQOptionIndex;
  int? get selectedPYQOptionIndex => _selectedPYQOptionIndex;
  bool _isPYQAnswered = false;
  bool get isPYQAnswered => _isPYQAnswered;

  void answerPYQ(int optionIndex) {
    if (!_isPYQAnswered) {
      _selectedPYQOptionIndex = optionIndex;
      _isPYQAnswered = true;
      incrementDailyActivity();
      notifyListeners();
    }
  }

  void resetPYQ() {
    _selectedPYQOptionIndex = null;
    _isPYQAnswered = false;
    notifyListeners();
  }

  void toggleBookmark(String questionId) {
    final index = _questions.indexWhere((q) => q.id == questionId);
    if (index != -1) {
      _questions[index].isBookmarked = !_questions[index].isBookmarked;
      notifyListeners();
    }
  }

  // Custom Test Builder State
  List<String> availableSubjects = [
    'Anatomy',
    'Physiology',
    'Biochemistry',
    'Pathology',
    'Pharmacology',
    'Microbiology',
    'Forensic Medicine',
    'Social & Preventive Medicine',
    'General Medicine',
    'Surgery',
    'Obstetrics & Gynecology',
    'Pediatrics'
  ];

  List<String> selectedSubjects = [];
  int selectedQuestionCount = 10;
  int selectedTimeMinutes = 15;

  void toggleSubjectSelection(String subject) {
    if (selectedSubjects.contains(subject)) {
      selectedSubjects.remove(subject);
    } else {
      selectedSubjects.add(subject);
    }
    notifyListeners();
  }

  void updateQuestionCount(int count) {
    selectedQuestionCount = count;
    notifyListeners();
  }

  void updateTimeMinutes(int minutes) {
    selectedTimeMinutes = minutes;
    notifyListeners();
  }

  // Active Test Execution State
  List<Question> _activeTestQuestions = [];
  List<Question> get activeTestQuestions => _activeTestQuestions;
  int _activeTestCurrentIndex = 0;
  int get activeTestCurrentIndex => _activeTestCurrentIndex;
  
  // Maps question index in active test to user's selected option index
  final Map<int, int> _activeTestAnswers = {};
  Map<int, int> get activeTestAnswers => _activeTestAnswers;
  
  bool _isActiveTestRunning = false;
  bool get isActiveTestRunning => _isActiveTestRunning;
  int _activeTestSecondsRemaining = 0;
  int get activeTestSecondsRemaining => _activeTestSecondsRemaining;

  void startCustomTest() {
    // Filter questions based on selected subjects, or take random if none selected
    List<Question> pool = [];
    if (selectedSubjects.isEmpty) {
      pool = List.from(_questions);
    } else {
      pool = _questions.where((q) => selectedSubjects.contains(q.subject)).toList();
    }

    if (pool.isEmpty) {
      // Fallback to all questions if subject pool is empty
      pool = List.from(_questions);
    }

    // Shuffle and take the requested number
    pool.shuffle();
    _activeTestQuestions = pool.take(selectedQuestionCount).toList();
    _activeTestCurrentIndex = 0;
    _activeTestAnswers.clear();
    _activeTestSecondsRemaining = selectedTimeMinutes * 60;
    _isActiveTestRunning = true;
    notifyListeners();
  }

  void selectTestOption(int optionIndex) {
    if (_isActiveTestRunning) {
      _activeTestAnswers[_activeTestCurrentIndex] = optionIndex;
      notifyListeners();
    }
  }

  void nextTestQuestion() {
    if (_activeTestCurrentIndex < _activeTestQuestions.length - 1) {
      _activeTestCurrentIndex++;
      notifyListeners();
    }
  }

  void previousTestQuestion() {
    if (_activeTestCurrentIndex > 0) {
      _activeTestCurrentIndex--;
      notifyListeners();
    }
  }

  void submitTest() {
    _isActiveTestRunning = false;
    incrementDailyActivity();
    notifyListeners();
  }

  void quitTest() {
    _isActiveTestRunning = false;
    _activeTestQuestions.clear();
    notifyListeners();
  }

  void tickTimer() {
    if (_isActiveTestRunning && _activeTestSecondsRemaining > 0) {
      _activeTestSecondsRemaining--;
      if (_activeTestSecondsRemaining == 0) {
        submitTest();
      }
      notifyListeners();
    }
  }

  // Constructor: Initialize questions and mock heatmap
  AppState() {
    _initializeMockHeatmap();
    _loadQuestions();
  }
  void jumpToQuestion(int index) {
  if (index >= 0 &&
      index < _activeTestQuestions.length) {
    _activeTestCurrentIndex = index;
    notifyListeners();
  }
}

void toggleReview(String questionId) {
  final index = _questions.indexWhere((q) => q.id == questionId);

  if (index != -1) {
    _questions[index].isMarkedForReview =
        !_questions[index].isMarkedForReview;
    notifyListeners();
  }
}

  void _loadQuestions() {
    _questions.addAll([
      Question(
        id: 'q1',
        category: 'NEET PG',
        subject: 'Pathology',
        vignette: 'A 45-year-old male presents with a painless, slow-growing swelling in the parotid region. Biopsy reveals a mix of epithelial cells and myoepithelial elements embedded in a chondromyxoid stroma. What is the most likely diagnosis?',
        options: [
          'Warthin\'s tumor (Adenolymphoma)',
          'Pleomorphic adenoma (Benign Mixed Tumor)',
          'Mucoepidermoid carcinoma',
          'Adenoid cystic carcinoma'
        ],
        correctOptionIndex: 1,
        explanation: 'Pleomorphic adenoma is the most common benign salivary gland tumor. Histologically, it shows a characteristic mixture of epithelial/myoepithelial structures and stromal chondromyxoid background. Warthin\'s tumor is characterized by bilayered oncocytic epithelium and lymphoid stroma.',
        highYieldFacts: [
          'Pleomorphic adenoma has a high rate of recurrence if not completely excised due to tiny pseudopods.',
          'Malignant transformation (Carcinoma ex pleomorphic adenoma) occurs in 2-10% of long-standing cases.'
        ],
        isBookmarked: false,
      ),
      Question(
        id: 'q2',
        category: 'INICET',
        subject: 'Pharmacology',
        vignette: 'A 32-year-old pregnant female at 28 weeks of gestation presents with severe headache, visual disturbances, and blood pressure of 165/110 mmHg. Urinalysis shows 3+ proteinuria. Which of the following is the drug of choice to prevent seizures in this patient?',
        options: [
          'Phenytoin infusion',
          'Intravenous Diazepam',
          'Magnesium Sulfate (MgSO4)',
          'Intravenous Labetalol'
        ],
        correctOptionIndex: 2,
        explanation: 'Magnesium Sulfate (MgSO4) is the established drug of choice for the prevention and treatment of eclamptic seizures. It acts by blocking NMDA receptors and causing cerebral vasodilation. Labetalol is used to lower high blood pressure but does not replace MgSO4 for seizure prophylaxis.',
        highYieldFacts: [
          'Therapeutic range of Magnesium is 4-7 mEq/L.',
          'Patellar reflex loss is the first sign of MgSO4 toxicity (occurs at 8-10 mEq/L); Calcium Gluconate (10% IV) is the antidote.'
        ],
        isBookmarked: true,
      ),
      Question(
        id: 'q3',
        category: 'FMGE',
        subject: 'Pediatrics',
        vignette: 'A 10-year-old boy presents with high fever, sore throat, and a diffuse erythematous rash that blanches on pressure. On examination, his tongue has a strawberry-like appearance. What is the causative organism?',
        options: [
          'Streptococcus pyogenes',
          'Staphylococcus aureus',
          'Corynebacterium diphtheriae',
          'Epstein-Barr virus'
        ],
        correctOptionIndex: 0,
        explanation: 'The patient presents with Scarlet Fever (Scarlatina), caused by erythrogenic exotoxin-producing Streptococcus pyogenes (Group A Beta-Hemolytic Streptococcus). Classic signs include a sandpaper-like rash, strawberry tongue, and Pastia\'s lines in skin folds.',
        highYieldFacts: [
          'Penicillin V or Amoxicillin remains the first-line treatment for Scarlet Fever.',
          'Complications include Acute Rheumatic Fever (preventable with antibiotics) and Post-Streptococcal Glomerulonephritis (not preventable).'
        ],
        isBookmarked: false,
      ),
      Question(
        id: 'q4',
        category: 'UPSC CMS',
        subject: 'Social & Preventive Medicine',
        vignette: 'Under the National Vector Borne Disease Control Programme (NVBDCP) of India, which of the following is the primary vector responsible for the transmission of Lymphatic Filariasis in urban environments?',
        options: [
          'Anopheles stephensi',
          'Culex quinquefasciatus',
          'Aedes aegypti',
          'Mansonia annulifera'
        ],
        correctOptionIndex: 1,
        explanation: 'Culex quinquefasciatus is the domestic pest mosquito that transmits Wuchereria bancrofti, the parasite responsible for Lymphatic Filariasis in urban areas of India. It breeds abundantly in polluted water channels, open drains, and sewage tanks.',
        highYieldFacts: [
          'Mass Drug Administration (MDA) for filariasis eradication uses a combination of DEC (Diethylcarbamazine), Albendazole, and sometimes Ivermectin.',
          'Culex quinquefasciatus is a night-biter with maximum activity between midnight and 2 AM.'
        ],
        isBookmarked: false,
      ),
      Question(
        id: 'q5',
        category: 'NEET PG',
        subject: 'Anatomy',
        vignette: 'A patient presents with weakness in abducting the arm beyond 15 degrees. On examination, there is also sensory loss over the lower half of the deltoid muscle. Which nerve is most likely damaged?',
        options: [
          'Suprascapular nerve',
          'Axillary nerve',
          'Radial nerve',
          'Musculocutaneous nerve'
        ],
        correctOptionIndex: 1,
        explanation: 'The axillary nerve (C5-C6) innervates the deltoid and teres minor muscles and provides sensory coverage to the lateral arm (badge area). Injury to this nerve leads to deltoid atrophy and inability to abduct the arm from 15 to 90 degrees.',
        highYieldFacts: [
          'Supraspinatus (suprascapular nerve) initiates abduction (first 15 degrees). Deltoid (axillary nerve) abducts from 15 to 90 degrees. Serratus anterior & Trapezius abduct beyond 90 degrees.',
          'Axillary nerve is commonly injured in anterior shoulder dislocations and surgical neck of humerus fractures.'
        ],
        isBookmarked: false,
      ),
      Question(
        id: 'q6',
        category: 'INICET',
        subject: 'Biochemistry',
        vignette: 'A 6-month-old male infant presents with developmental delay, microcephaly, and a musty/mousy odor to his urine. The mother reports that the baby is fair-skinned compared to siblings. Which enzyme deficiency is responsible?',
        options: [
          'Homogentisate oxidase',
          'Phenylalanine hydroxylase',
          'Tyrosinase',
          'Branched-chain alpha-keto acid dehydrogenase'
        ],
        correctOptionIndex: 1,
        explanation: 'The infant is suffering from Phenylketonuria (PKU), an autosomal recessive disorder caused by deficiency of Phenylalanine Hydroxylase (PAH). This leads to accumulation of phenylalanine and deficiency of tyrosine. The musty odor is due to phenylacetate. Tyrosine deficiency leads to fair hair and skin.',
        highYieldFacts: [
          'PKU patients require lifetime dietary restriction of phenylalanine and supplementation of tyrosine.',
          'Aspartame contains phenylalanine and is contraindicated in PKU patients.'
        ],
        isBookmarked: false,
      ),
      Question(
        id: 'q7',
        category: 'FMGE',
        subject: 'Obstetrics & Gynecology',
        vignette: 'A 24-year-old primigravida at 10 weeks of gestation presents with painless vaginal bleeding. Ultrasound examination shows a "snowstorm appearance" in the uterine cavity with no fetus or gestational sac visible. What is the most likely karyotype of this condition?',
        options: [
          '46, XX (all paternal origin)',
          '69, XXY',
          '45, XO',
          '47, XXY'
        ],
        correctOptionIndex: 0,
        explanation: 'The clinical picture of painless bleeding, no fetus, and a "snowstorm" appearance on ultrasound is diagnostic of a Complete Hydatidiform Mole. Complete moles typically have a diploid karyotype (most commonly 46, XX) where all chromosomes are of paternal origin (androgenetic, due to fertilization of an empty ovum). Partial moles are triploid (69, XXY).',
        highYieldFacts: [
          'Complete moles carry a 15-20% risk of malignant progression to choriocarcinoma, whereas partial moles have <5% risk.',
          'Serum beta-hCG is extremely elevated in complete moles, often >100,000 mIU/mL.'
        ],
        isBookmarked: false,
      ),
    ]);
  }
}

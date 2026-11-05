import 'package:flutter/foundation.dart' show Uint8List;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'package:neet_app/models/optional.dart';
import '../services/api_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/notification_service.dart';
import '../models/question.dart';
import '../models/task_item.dart';
import '../models/subject_model.dart';

class AppState extends ChangeNotifier {
  // Navigation State: 0 -> GT Mode, 1 -> Home, 2 -> Profile
  int _currentIndex = 1;
  int get currentIndex => _currentIndex;

  set currentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  // Timer for active test - using ValueNotifier to avoid full rebuilds
  final ValueNotifier<int> _timerSecondsRemaining = ValueNotifier<int>(0);
  ValueNotifier<int> get timerSecondsRemaining => _timerSecondsRemaining;
  int get activeTestSecondsRemaining => _timerSecondsRemaining.value;
  set activeTestSecondsRemaining(int value) =>
      _timerSecondsRemaining.value = value;

  // Onboarding & Payment State
  bool _isRegistered = false;
  bool get isRegistered => _isRegistered;

  bool _isPhoneVerified = false;
  bool get isPhoneVerified => _isPhoneVerified;

  // Firebase Phone Auth State
  String? _firebaseVerificationId;
  String? get firebaseVerificationId => _firebaseVerificationId;
  bool _isFirebaseOtpSent = false;
  bool get isFirebaseOtpSent => _isFirebaseOtpSent;
  String? _pendingFirebasePhoneNumber;
  String? get pendingFirebasePhoneNumber => _pendingFirebasePhoneNumber;

  // Backend OTP State (development/testing flow)
  bool _isBackendOtpSent = false;
  bool get isBackendOtpSent => _isBackendOtpSent;

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  bool _isMedicalIdUploaded = false;
  bool get isMedicalIdUploaded => _isMedicalIdUploaded;

  String _medicalIdVerificationStatus =
      'none'; // 'none', 'pending', 'approved', 'rejected'
  String get medicalIdVerificationStatus => _medicalIdVerificationStatus;

  bool _isSubscriptionPaid = false;
  bool get isSubscriptionPaid => _isSubscriptionPaid;

  // Target destination after authentication
  String? _pendingNavigationTarget;
  String? get pendingNavigationTarget => _pendingNavigationTarget;

  void setPendingNavigationTarget(String target) {
    _pendingNavigationTarget = target;
    notifyListeners();
  }

  void clearPendingNavigationTarget() {
    _pendingNavigationTarget = null;
    notifyListeners();
  }

  String? lastError;
  String? lastDebugOtp;
  String? thoughtOfTheDay;
  bool _isRestoringSession = true;
  bool get isRestoringSession => _isRestoringSession;

  String _activePlan = '';
  String get activePlan => _activePlan;

  // New Registration Data Fields
  String _registerName = '';
  String get registerName => _registerName;
  String _registerEmail = '';
  String get registerEmail => _registerEmail;
  String _registerPhone = '';
  String get registerPhone => _registerPhone;
  String _registerState = '';
  String get registerState => _registerState;
  String _registerUniversity = '';
  String get registerUniversity => _registerUniversity;
  String _registerMedicalCollege = '';
  String get registerMedicalCollege => _registerMedicalCollege;
  String _registerYear = '';
  String get registerYear => _registerYear;
  String _registerPassword = "";
  String get registerPassword => _registerPassword;

  // Registration metadata from backend
  final List<StateModel> _states = [];
  List<StateModel> get states => _states;

  final List<UniversityModel> _universities = [];
  List<UniversityModel> get universities => _universities;

  final List<CollegeModel> _colleges = [];
  List<CollegeModel> get colleges => _colleges;

  final List<YearModel> _years = [];
  List<YearModel> get years => _years;

  bool _isLoadingRegistrationMetadata = false;
  bool get isLoadingRegistrationMetadata => _isLoadingRegistrationMetadata;

  String? _registrationMetadataError;
  String? get registrationMetadataError => _registrationMetadataError;

  // Subscription Duration & Expiry
  String _subscriptionDuration = '';
  String get subscriptionDuration => _subscriptionDuration;
  int _subscriptionAmount = 0;
  int get subscriptionAmount => _subscriptionAmount;
  DateTime? _subscriptionExpiry;
  DateTime? get subscriptionExpiry => _subscriptionExpiry;

  // Profile Image State
  String? _profileImageUrl;
  String? get profileImageUrl => _profileImageUrl;
  bool _isUploadingProfileImage = false;
  bool get isUploadingProfileImage => _isUploadingProfileImage;
  String? _profileImageError;
  String? get profileImageError => _profileImageError;

  // Previous Test History
  final List<Map<String, dynamic>> _testHistory = [];
  List<Map<String, dynamic>> get testHistory => _testHistory;

  // Home Screen Bookmarks
  List<Map<String, dynamic>> _homeBookmarks = [];
  List<Map<String, dynamic>> get homeBookmarks => _homeBookmarks;
  bool _isLoadingHomeBookmarks = false;
  bool get isLoadingHomeBookmarks => _isLoadingHomeBookmarks;

  // Home Data Loading State
  bool _isLoadingHomeData = false;

  // Question of the Day
  Map<String, dynamic>? _questionOfTheDay;
  Map<String, dynamic>? get questionOfTheDay => _questionOfTheDay;

  bool _isLoadingQuestionOfTheDay = false;
  bool get isLoadingQuestionOfTheDay => _isLoadingQuestionOfTheDay;

  // QOD 24-hour cache
  DateTime? _questionOfTheDayFetchedAt;
  DateTime? get questionOfTheDayFetchedAt => _questionOfTheDayFetchedAt;

  static const Duration _qodCacheTtl = Duration(hours: 24);

  bool _isQuestionOfTheDayCacheValid() {
    if (_questionOfTheDayFetchedAt == null) return false;
    return DateTime.now().difference(_questionOfTheDayFetchedAt!) <
        _qodCacheTtl;
  }

  // QOD Bookmark State
  List<Map<String, dynamic>> _qodBookmarks = [];
  List<Map<String, dynamic>> get qodBookmarks => _qodBookmarks;
  bool _isLoadingQodBookmarks = false;
  bool get isLoadingQodBookmarks => _isLoadingQodBookmarks;

  // QOTD Answer State
  String? _questionOfTheDaySelectedAnswer;
  String? get questionOfTheDaySelectedAnswer => _questionOfTheDaySelectedAnswer;

  bool _isQuestionOfTheDayAnswered = false;
  bool get isQuestionOfTheDayAnswered => _isQuestionOfTheDayAnswered;

  String? _questionOfTheDayAnsweredQuestionId;

  Future<void> answerQuestionOfTheDay(String option) async {
    if (_isQuestionOfTheDayAnswered) return;

    final qotd = _questionOfTheDay;
    if (qotd == null) return;

    // Track the user's selected answer for UI feedback without locking the answered state.
    _questionOfTheDaySelectedAnswer = option;

    final questionData = qotd['question'] is Map
        ? qotd['question'] as Map
        : qotd;

    final questionId = int.tryParse(
      (questionData['id'] ?? qotd['question_id'] ?? qotd['id'] ?? '')
          .toString(),
    );

    if (questionId == null || questionId <= 0) {
      print('QOD: Missing or invalid question ID');
      notifyListeners();
      return;
    }

    try {
      final response = await ApiService.submitDailyQuestionAttempt(
        questionId: questionId,
        selectedAnswer: option,
      );

      if (response['success'] == true) {
        final resultData = response['data'];
        if (resultData is Map) {
          _questionOfTheDay!['correct_answer'] = resultData['correct_answer'];
          _questionOfTheDay!['explanation'] = resultData['explanation'] ?? '';
          _questionOfTheDay!['answer_image'] = resultData['answer_image'];
        }
        _questionOfTheDayAnsweredQuestionId = questionId.toString();
        _isQuestionOfTheDayAnswered = true;
        await _persistQodCache();
        await _persistQodAnswerState(questionId.toString());
      } else {
        print('QOD: Attempt submission failed - ${response['error']}');
        // Keep _isQuestionOfTheDayAnswered false so the user can retry.
      }
    } catch (e) {
      print('QOD: Attempt submission exception - $e');
      // Keep _isQuestionOfTheDayAnswered false so the user can retry.
    }

    notifyListeners();
  }

  Future<void> submitQodAttempt(String selectedAnswer) async {
    final qotd = _questionOfTheDay;
    if (qotd == null) return;

    final questionData = qotd['question'] is Map
        ? qotd['question'] as Map
        : qotd;

    final questionId = int.tryParse(
      (questionData['id'] ?? qotd['question_id'] ?? qotd['id'] ?? '')
          .toString(),
    );

    if (questionId == null || questionId <= 0) {
      print('QOD: Invalid question ID');
      return;
    }

    try {
      print(
        '🔄 QOD: Submitting attempt (questionId=$questionId, answer=$selectedAnswer)',
      );

      final response = await ApiService.submitDailyQuestionAttempt(
        questionId: questionId,
        selectedAnswer: selectedAnswer,
      );

      if (response['success'] == true) {
        print('✅ QOD: Attempt submitted successfully');

        _questionOfTheDaySelectedAnswer = selectedAnswer;
        _isQuestionOfTheDayAnswered = true;
        _questionOfTheDayAnsweredQuestionId = questionId.toString();

        final resultData = response['data'];
        if (resultData is Map) {
          _questionOfTheDay!['correct_answer'] = resultData['correct_answer'];
          _questionOfTheDay!['explanation'] = resultData['explanation'] ?? '';
          _questionOfTheDay!['answer_image'] = resultData['answer_image'];
        }

        await _persistQodAnswerState(questionId.toString());

        notifyListeners();
      } else {
        print('❌ QOD: Attempt submission failed - ${response['error']}');
      }
    } catch (e) {
      print('❌ QOD: Attempt submission exception - $e');
    }
  }

  Future<void> _persistQodAnswerState(String questionId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('qod_answered_question_id', questionId);
      await prefs.setBool('qod_is_answered', true);
      await prefs.setString(
        'qod_selected_answer',
        _questionOfTheDaySelectedAnswer ?? '',
      );
    } catch (e) {
      print('Error persisting QOD answer state: $e');
    }
  }

  Future<void> _restoreQodAnswerState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final answeredQuestionId = prefs.getString('qod_answered_question_id');
      final isAnswered = prefs.getBool('qod_is_answered') ?? false;
      final selectedAnswer = prefs.getString('qod_selected_answer');

      // Only restore if the answered question ID matches current QOD
      final currentQotd = _questionOfTheDay;
      if (currentQotd != null && answeredQuestionId != null) {
        final currentQuestionId =
            currentQotd['id']?.toString() ??
            currentQotd['question_id']?.toString() ??
            '';
        if (currentQuestionId == answeredQuestionId && isAnswered) {
          _isQuestionOfTheDayAnswered = true;
          _questionOfTheDaySelectedAnswer = selectedAnswer?.isNotEmpty == true
              ? selectedAnswer
              : null;
          _questionOfTheDayAnsweredQuestionId = answeredQuestionId;
          print(
            '🟢 QOD: Restored answered state for question $answeredQuestionId',
          );
        } else if (currentQuestionId != answeredQuestionId) {
          // Different question, clear stale answer state
          await _clearQodAnswerState();
        }
      }
    } catch (e) {
      print('Error restoring QOD answer state: $e');
    }
  }

  void resetQuestionOfTheDayAnswer() {
    _questionOfTheDaySelectedAnswer = null;
    _isQuestionOfTheDayAnswered = false;
    _questionOfTheDayAnsweredQuestionId = null;
    _clearQodAnswerState();
  }

  Future<void> _clearQodAnswerState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('qod_answered_question_id');
      await prefs.remove('qod_is_answered');
      await prefs.remove('qod_selected_answer');
    } catch (e) {
      print('Error clearing QOD answer state: $e');
    }
  }

  // Public method to initialize QOD cache on app start
  Future<void> initializeQodCache() async {
    await _restoreQodCache();
    await _restoreQodAnswerState();
  }

  // QOD Bookmark State
  bool get isQuestionOfTheDayBookmarked {
    final qotd = _questionOfTheDay;
    if (qotd == null) return false;
    final questionId =
        qotd['id']?.toString() ?? qotd['question_id']?.toString() ?? '';
    if (questionId.isEmpty) return false;
    return _qodBookmarks.any(
      (b) =>
          (b['question_id']?.toString() ?? b['id']?.toString() ?? '') ==
          questionId,
    );
  }

  Future<void> toggleQuestionOfTheDayBookmark() async {
    final qotd = _questionOfTheDay;
    if (qotd == null) return;

    final questionId =
        qotd['id']?.toString() ?? qotd['question_id']?.toString() ?? '';
    final parsedQuestionId = int.tryParse(questionId);

    if (parsedQuestionId == null) {
      print('QOD: Cannot bookmark without a valid question ID');
      return;
    }

    final existingIndex = _qodBookmarks.indexWhere(
      (b) =>
          (b['question_id']?.toString() ?? b['id']?.toString() ?? '') ==
          questionId,
    );

    final newBookmarkedState = !isQuestionOfTheDayBookmarked;

    try {
      print(
        '🔄 QOD: Syncing bookmark with backend (questionId=$questionId, bookmarked=$newBookmarkedState)',
      );
      final response = await ApiService.toggleDailyQuestionBookmark(
        questionId: parsedQuestionId,
      );
      if (response['success'] == true) {
        print('✅ QOD: Bookmark synced with backend');
        if (newBookmarkedState) {
          if (existingIndex == -1) {
            _qodBookmarks.insert(0, {
              ...qotd,
              'is_bookmarked': true,
              'question_id': parsedQuestionId,
            });
          } else {
            _qodBookmarks[existingIndex] = {
              ..._qodBookmarks[existingIndex],
              'is_bookmarked': true,
            };
          }
        } else {
          if (existingIndex != -1) {
            _qodBookmarks.removeAt(existingIndex);
          }
        }
        await fetchQuestionOfTheDayBookmarks();
      } else {
        print('❌ QOD: Backend bookmark sync failed - ${response['error']}');
        // No local state change — nothing to roll back.
      }
    } catch (e) {
      print('❌ QOD: Backend bookmark sync exception - $e');
      // No local state change — nothing to roll back.
    }

    notifyListeners();
  }

  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  bool _vibrationEnabled = true;
  bool get vibrationEnabled => _vibrationEnabled;

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void toggleVibration(bool value) {
    _vibrationEnabled = value;
    notifyListeners();
  }

  Future<bool> registerUser({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
    required int stateId,
    required int universityId,
    required int medicalCollegeId,
    required int yearId,
  }) async {
    // Validate password match before making API call
    if (password != confirmPassword) {
      return false;
    }

    // Format mobile number: 10 digits -> +91XXXXXXXXXX, if already +91 don't add twice
    String formattedMobile = phone.trim();
    if (formattedMobile.startsWith('+91')) {
      // Already has +91 prefix
    } else if (formattedMobile.length == 10) {
      formattedMobile = '+91$formattedMobile';
    } else if (formattedMobile.length > 10 &&
        !formattedMobile.startsWith('+91')) {
      // Remove any leading zeros or country code that's not +91
      formattedMobile = formattedMobile.replaceAll(RegExp(r'^[0+]+'), '');
      if (formattedMobile.length == 10) {
        formattedMobile = '+91$formattedMobile';
      } else if (!formattedMobile.startsWith('+91')) {
        formattedMobile = '+91$formattedMobile';
      }
    }

    // Store registration data for later use after Firebase verification
    _pendingRegistrationData = _PendingRegistrationData(
      name: name,
      email: email,
      phone: phone,
      formattedMobile: formattedMobile,
      password: password,
      stateId: stateId,
      universityId: universityId,
      medicalCollegeId: medicalCollegeId,
      yearId: yearId,
    );

    try {
      print('🟢 AppState: Initiating Firebase Phone Auth for $formattedMobile');

      // Send OTP via Firebase Phone Authentication
      await FirebaseAuthService.sendOtp(
        phoneNumber: formattedMobile,
        onCodeSent: (verificationId, resendToken) {
          _firebaseVerificationId = verificationId;
          _pendingFirebasePhoneNumber = formattedMobile;
          _isFirebaseOtpSent = true;
          notifyListeners();
          print('🟢 AppState: Firebase OTP sent successfully');
        },
        onVerificationCompleted: (credential) {
          // Auto-verification completed (Android only)
          print('🟢 AppState: Firebase auto-verification completed');
        },
        onVerificationFailed: (error) {
          _isFirebaseOtpSent = false;
          _pendingRegistrationData = null;
          lastError = _mapFirebaseAuthError(error);
          notifyListeners();
          print(
            '🔴 AppState: Firebase verification failed: ${error.code} - ${error.message}',
          );
        },
        onCodeAutoRetrievalTimeout: (verificationId) {
          _firebaseVerificationId = verificationId;
          notifyListeners();
          print('🟡 AppState: Firebase auto-retrieval timeout');
        },
        timeoutSeconds: 60,
      );

      // Wait a bit for the async callbacks to complete
      await Future.delayed(const Duration(milliseconds: 500));

      if (_isFirebaseOtpSent && _firebaseVerificationId != null) {
        lastError = null;
        // Store display names for UI
        final state = _states.firstWhere(
          (s) => s.id == stateId,
          orElse: () => StateModel(id: stateId, name: ''),
        );
        final university = _universities.firstWhere(
          (u) => u.id == universityId,
          orElse: () => UniversityModel(id: universityId, name: ''),
        );
        final college = _colleges.firstWhere(
          (c) => c.id == medicalCollegeId,
          orElse: () => CollegeModel(id: medicalCollegeId, name: ''),
        );
        final year = _years.firstWhere(
          (y) => y.id == yearId,
          orElse: () => YearModel(id: yearId, name: ''),
        );

        _registerName = name;
        _registerEmail = email;
        _registerPhone = phone;
        _registerState = state.name;
        _registerUniversity = university.name;
        _registerMedicalCollege = college.name;
        _registerYear = year.name;
        _isRegistered = true; // Mark as registered (pending phone verification)
        notifyListeners();
        return true;
      } else {
        _pendingRegistrationData = null;
        return false;
      }
    } catch (e) {
      _pendingRegistrationData = null;
      _isFirebaseOtpSent = false;
      lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Register user via Django backend (development/testing flow)
  /// This creates PendingRegistration with OTP and returns it for display in DEBUG mode
  Future<bool> registerUserBackend({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
    required int stateId,
    required int universityId,
    required int medicalCollegeId,
    required int yearId,
  }) async {
    lastError = null;

    // Validate password match before making API call
    if (password != confirmPassword) {
      lastError = 'Passwords do not match';
      return false;
    }

    // Format mobile number: 10 digits -> +91XXXXXXXXXX, if already +91 don't add twice
    String formattedMobile = phone.trim();
    if (formattedMobile.startsWith('+91')) {
      // Already has +91 prefix
    } else if (formattedMobile.length == 10) {
      formattedMobile = '+91$formattedMobile';
    } else if (formattedMobile.length > 10 &&
        !formattedMobile.startsWith('+91')) {
      // Remove any leading zeros or country code that's not +91
      formattedMobile = formattedMobile.replaceAll(RegExp(r'^[0+]+'), '');
      if (formattedMobile.length == 10) {
        formattedMobile = '+91$formattedMobile';
      } else if (!formattedMobile.startsWith('+91')) {
        formattedMobile = '+91$formattedMobile';
      }
    }

    // Store registration data for later use after OTP verification
    _pendingRegistrationData = _PendingRegistrationData(
      name: name,
      email: email,
      phone: phone,
      formattedMobile: formattedMobile,
      password: password,
      stateId: stateId,
      universityId: universityId,
      medicalCollegeId: medicalCollegeId,
      yearId: yearId,
    );

    try {
      print('🟢 AppState: Registering user via Django backend');

      final response = await ApiService.register({
        'full_name': name,
        'email': email,
        'mobile': formattedMobile,
        'password': password,
        'confirm_password': password,
        'state': stateId,
        'medical_university': universityId,
        'medical_college': medicalCollegeId,
        'year_of_study': yearId,
      });

      if (response['success'] == true) {
        // Store the OTP from backend response for display (DEBUG mode only)
        if (response['data'] is Map && response['data']['otp'] != null) {
          lastDebugOtp = response['data']['otp'].toString();
          print(
            '🟢 AppState: Backend OTP received: ${response['data']['otp']}',
          );
        }
        _isBackendOtpSent = true;
        _isRegistered = true; // Mark as registered (pending phone verification)
        notifyListeners();
        return true;
      } else {
        lastError = ApiService.errorMessage(
          response['error'],
          'Registration failed',
        );
        notifyListeners();
        return false;
      }
    } catch (e) {
      lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Verify registration OTP via Django backend (development/testing flow)
  /// This verifies the OTP against PendingRegistration and creates the user
  Future<bool> verifyRegistrationOtpBackend(String otp) async {
    lastError = null;

    if (_pendingRegistrationData == null) {
      lastError = 'Registration data not found. Please register again.';
      return false;
    }

    final data = _pendingRegistrationData!;

    try {
      print('🟢 AppState: Verifying registration OTP via Django backend');

      final response = await ApiService.verifyRegistrationOtp(
        email: data.email,
        otp: otp,
      );

      if (response['success'] == true) {
        _isPhoneVerified = true;
        _pendingRegistrationData = null;
        _isBackendOtpSent = false;
        _isFirebaseOtpSent = false;
        _firebaseVerificationId = null;
        _pendingFirebasePhoneNumber = null;

        notifyListeners();
        return true;
      } else {
        lastError = ApiService.errorMessage(response['error'], 'Invalid OTP');
        notifyListeners();
        return false;
      }
    } catch (e) {
      lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Verify Firebase OTP and then create user in Django backend
  Future<bool> verifyRegistrationOtp(String otp) async {
    lastError = null;

    if (_pendingRegistrationData == null) {
      lastError = 'Registration data not found. Please register again.';
      return false;
    }

    if (_firebaseVerificationId == null) {
      lastError = 'Verification session expired. Please request OTP again.';
      return false;
    }

    try {
      print('🟢 AppState: Verifying Firebase OTP');

      // Verify OTP with Firebase
      await FirebaseAuthService.verifyOtp(
        otp: otp,
        onSuccess: (userCredential) async {
          print(
            '🟢 AppState: Firebase OTP verified, creating user in Django backend',
          );

          final data = _pendingRegistrationData!;

          // Now create user in Django backend
          final response = await ApiService.register({
            'full_name': data.name,
            'email': data.email,
            'mobile': data.formattedMobile,
            'password': data.password,
            'confirm_password': data.password,
            'state': data.stateId,
            'medical_university': data.universityId,
            'medical_college': data.medicalCollegeId,
            'year_of_study': data.yearId,
          });

          if (response['success']) {
            _isPhoneVerified = true;
            _pendingRegistrationData = null;
            _firebaseVerificationId = null;
            _pendingFirebasePhoneNumber = null;
            _isFirebaseOtpSent = false;

            if (response['data'] is Map) {
              lastDebugOtp = (response['data'] as Map)['otp']?.toString();
            }

            notifyListeners();
          } else {
            lastError = ApiService.errorMessage(
              response['error'],
              'Account creation failed',
            );
            notifyListeners();
          }
        },
        onFailure: (error) {
          lastError = _mapFirebaseAuthError(error);
          notifyListeners();
          print(
            '🔴 AppState: Firebase OTP verification failed: ${error.code} - ${error.message}',
          );
        },
      );

      // Wait for async callbacks
      await Future.delayed(const Duration(milliseconds: 500));

      return _isPhoneVerified;
    } catch (e) {
      lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Resend Firebase OTP
  Future<bool> resendFirebaseOtp() async {
    if (_pendingFirebasePhoneNumber == null) {
      lastError = 'Phone number not found. Please register again.';
      return false;
    }

    try {
      print('🟢 AppState: Resending Firebase OTP');

      await FirebaseAuthService.resendOtp(
        phoneNumber: _pendingFirebasePhoneNumber!,
        onCodeSent: (verificationId, resendToken) {
          _firebaseVerificationId = verificationId;
          notifyListeners();
          print('🟢 AppState: Firebase OTP resent successfully');
        },
        onVerificationCompleted: (credential) {
          print('🟢 AppState: Firebase auto-verification completed on resend');
        },
        onVerificationFailed: (error) {
          lastError = _mapFirebaseAuthError(error);
          notifyListeners();
        },
        onCodeAutoRetrievalTimeout: (verificationId) {
          _firebaseVerificationId = verificationId;
          notifyListeners();
        },
        timeoutSeconds: 60,
      );

      await Future.delayed(const Duration(milliseconds: 500));
      return _firebaseVerificationId != null;
    } catch (e) {
      lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Map Firebase Auth errors to user-friendly messages
  String _mapFirebaseAuthError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-phone-number':
        return 'Invalid phone number format. Please enter a valid phone number.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      case 'quota-exceeded':
        return 'SMS quota exceeded. Please try again later.';
      case 'invalid-verification-code':
      case 'invalid-verification-id':
        return 'Invalid OTP. Please check and try again.';
      case 'session-expired':
        return 'OTP expired. Please request a new code.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'missing-verification-id':
        return 'Verification session expired. Please request OTP again.';
      case 'missing-resend-token':
        return 'Unable to resend OTP. Please request OTP again.';
      case 'credential-already-in-use':
        return 'This phone number is already registered.';
      case 'operation-not-allowed':
        return 'Phone authentication is not enabled. Please contact support.';
      default:
        return error.message ?? 'Phone verification failed. Please try again.';
    }
  }

  void verifyPhone() {
    _isPhoneVerified = true;
    notifyListeners();
  }

  void navigateToLogin() {
    _isRegistered = true;
    _isPhoneVerified = true;
    notifyListeners();
  }

  // Private class to hold pending registration data
  _PendingRegistrationData? _pendingRegistrationData;

  Future<bool> loginUser(String email, String password) async {
    lastError = null;
    try {
      final response = await ApiService.login(email, password);
      if (response['success']) {
        _isLoggedIn = true;
        _isRegistered = true;
        _isPhoneVerified = true;
        await fetchProfile();
        await refreshSubscriptionAccess();
        await _persistSession();
        // Load performance data from backend
        await fetchPerformance();
        await fetchPerformanceHistory();
        await fetchHeatmap();
        await fetchStreak();
        notifyListeners();
        return true;
      } else {
        lastError = ApiService.errorMessage(response['error'], 'Login failed');
        return false;
      }
    } catch (e) {
      lastError = e.toString();
      return false;
    }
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

  Future<bool> choosePlanAndPay(
    String plan, {
    required int months,
    required int price,
    int? planId,
  }) async {
    lastError = null;
    try {
      int? effectivePlanId = planId;

      // If no planId provided, fetch available plans and use the first active one
      if (effectivePlanId == null) {
        final plansResponse = await ApiService.getSubscriptionPlans();
        if (plansResponse['success'] == true && plansResponse['data'] is List) {
          final plans = plansResponse['data'] as List;
          if (plans.isNotEmpty) {
            // Find the plan matching the selected months, or use the first active plan
            final matchingPlan = plans.firstWhere(
              (p) => p['months'] == months,
              orElse: () => plans.first,
            );
            effectivePlanId = matchingPlan['id'];
          }
        }
      }

      effectivePlanId ??= 1;

      final response = await ApiService.devActivateSubscription(
        planId: effectivePlanId,
      );
      if (response['success'] != true) {
        lastError = ApiService.errorMessage(
          response['error'],
          'Could not activate plan',
        );
        notifyListeners();
        return false;
      }
      final data = response['data'] is Map ? response['data'] as Map : {};
      _activePlan = data['plan']?.toString() ?? plan;
      _subscriptionDuration = "$months Month${months > 1 ? 's' : ''}";
      _subscriptionAmount = price;
      if (data['end_date'] != null) {
        _subscriptionExpiry = DateTime.tryParse(data['end_date'].toString());
      } else {
        _subscriptionExpiry = DateTime.now().add(Duration(days: months * 30));
      }
      _isSubscriptionPaid =
          data['access'] == true || data['active'] == true || true;
      await _persistSession();
      notifyListeners();
      return true;
    } catch (e) {
      lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshSubscriptionAccess() async {
    final response = await ApiService.checkSubscriptionAccess();
    if (response['success'] == true && response['data'] is Map) {
      _isSubscriptionPaid = response['data']['access'] == true;
    }
    final mine = await ApiService.getMySubscription();
    if (mine['success'] == true && mine['data'] is Map) {
      final data = mine['data'] as Map;
      _activePlan = data['plan']?.toString() ?? _activePlan;
      if (data['end_date'] != null) {
        _subscriptionExpiry = DateTime.tryParse(data['end_date'].toString());
      }
      if (data['active'] == true) _isSubscriptionPaid = true;
    }
    await _persistSession();
    notifyListeners();
  }

  Future<void> fetchProfile() async {
    final response = await ApiService.getProfile();
    if (response['success'] != true || response['data'] is! Map) return;
    final data = response['data'] as Map;
    _registerName = data['full_name']?.toString() ?? _registerName;
    _registerEmail = data['email']?.toString() ?? _registerEmail;
    _registerPhone = data['mobile']?.toString() ?? _registerPhone;
    _registerState =
        (data['state'] is Map ? data['state']['name'] : data['state'])
            ?.toString() ??
        _registerState;
    _registerUniversity =
        (data['medical_university'] is Map
                ? data['medical_university']['name']
                : null)
            ?.toString() ??
        _registerUniversity;
    _registerMedicalCollege =
        (data['medical_college'] is Map
                ? data['medical_college']['name']
                : null)
            ?.toString() ??
        _registerMedicalCollege;
    _registerYear =
        (data['year_of_study'] is Map ? data['year_of_study']['name'] : null)
            ?.toString() ??
        _registerYear;
    notifyListeners();
  }

  Future<void> _persistSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', _isLoggedIn);
    await prefs.setBool('is_registered', _isRegistered);
    await prefs.setBool('is_phone_verified', _isPhoneVerified);
    await prefs.setBool('is_subscribed', _isSubscriptionPaid);
    await prefs.setString('register_name', _registerName);
    await prefs.setString('register_email', _registerEmail);
    await prefs.setString('register_phone', _registerPhone);
  }

  Future<bool> restoreSession() async {
    _isRestoringSession = true;
    notifyListeners();
    await loadCountdowns();
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      final loggedIn = prefs.getBool('is_logged_in') ?? false;
      if (token == null || token.isEmpty || !loggedIn) {
        return false;
      }
      _isLoggedIn = true;
      _isRegistered = true;
      _isPhoneVerified = true;
      _registerName = prefs.getString('register_name') ?? '';
      _registerEmail = prefs.getString('register_email') ?? '';
      _registerPhone = prefs.getString('register_phone') ?? '';
      await fetchProfile();
      await refreshSubscriptionAccess();
      // Load performance data from backend
      await fetchPerformance();
      await fetchPerformanceHistory();
      await fetchHeatmap();
      await fetchStreak();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('restoreSession failed: $e');
      return false;
    } finally {
      _isRestoringSession = false;
      notifyListeners();
    }
  }

  Future<void> resetOnboarding() async {
    _isRegistered = false;
    _isPhoneVerified = false;
    _isLoggedIn = false;
    _isMedicalIdUploaded = false;
    _medicalIdVerificationStatus = 'none';
    _isSubscriptionPaid = false;
    _activePlan = '';
    _subscriptionDuration = '';
    _subscriptionAmount = 0;
    _subscriptionExpiry = null;
    _registerName = '';
    _registerEmail = '';
    _registerPhone = '';
    _registerState = '';
    _registerUniversity = '';
    _registerMedicalCollege = '';
    _registerYear = '';
    _testHistory.clear();
    // Clear user-specific auth data, but preserve bookmarks, daily goals, study activity
    _profileImageUrl = null;
    _currentStreak = 0;
    _longestStreak = 0;
    _lastActivityDate = null;
    _questions.clear();
    _performanceOverall.clear();
    _performanceNationalRank = 0;
    _questionOfTheDay = null;
    _questionOfTheDayFetchedAt = null;
    _questionOfTheDayAnsweredQuestionId = null;
    _isQuestionOfTheDayAnswered = false;
    _questionOfTheDaySelectedAnswer = null;
    await _clearQodCache();
    await _clearQodAnswerState();
    _activeTestQuestions.clear();
    _activeTestAnswers.clear();
    _activeTestGuesses.clear();
    _activeTestReviewed.clear();
    _questionStartTimes.clear();
    _questionAnsweringTimes.clear();
    _questionReviewingTimes.clear();
    _activeExamId = null;
    _activeAttemptId = null;
    _isPyqSession = false;
    thoughtOfTheDay = null;
    notifyListeners();
  }

  Future<void> logout() async {
    await ApiService.logout();
    await resetOnboarding();
    _currentIndex = 1;
    notifyListeners();
  }

  // Profile Image Methods
  Future<bool> uploadProfileImage(XFile imageFile) async {
    _isUploadingProfileImage = true;
    _profileImageError = null;
    notifyListeners();

    try {
      final response = await ApiService.uploadProfileImage(imageFile);
      if (response['success'] == true) {
        final data = response['data'];
        if (data is Map && data['profile_image'] != null) {
          _profileImageUrl = data['profile_image'].toString();
        } else if (data is String) {
          _profileImageUrl = data;
        }
        _isUploadingProfileImage = false;
        notifyListeners();
        return true;
      } else {
        _profileImageError = ApiService.errorMessage(
          response['error'],
          'Upload failed',
        );
        _isUploadingProfileImage = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _profileImageError = e.toString();
      _isUploadingProfileImage = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProfileImage() async {
    _isUploadingProfileImage = true;
    notifyListeners();

    try {
      final response = await ApiService.deleteProfileImage();
      debugPrint('DELETE /api/profile/image/ response: $response');
      if (response['success'] == true) {
        _profileImageUrl = null;
        _isUploadingProfileImage = false;
        notifyListeners();
        return true;
      } else {
        _profileImageError = ApiService.errorMessage(
          response['error'],
          'Delete failed',
        );
        _isUploadingProfileImage = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      debugPrint('DELETE /api/profile/image/ exception: $e');
      _profileImageError = e.toString();
      _isUploadingProfileImage = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchProfileImage() async {
    final response = await ApiService.getProfile();
    if (response['success'] == true && response['data'] is Map) {
      final data = response['data'] as Map;
      _profileImageUrl = data['profile_image']?.toString();
      notifyListeners();
    }
  }

  // Start exam with custom list of questions
  void startCustomQuestionTest(List<Question> customList, int durationMins) {
    _activeTestQuestions = customList
        .map((q) => q.copyWith(isGuessed: false, isMarkedForReview: false))
        .toList();
    _activeTestCurrentIndex = 0;
    _activeTestAnswers.clear();
    _activeTestGuesses.clear();

    _timerSecondsRemaining.value = durationMins * 60;
    _isActiveTestRunning = true;
    notifyListeners();
  }

  // Today's Plan Checklist
  final List<TaskItem> _todayTasks = [];
  List<TaskItem> get todayTasks => _todayTasks;

  Future<void> fetchTodos() async {
    final response = await ApiService.getTodos();
    if (response['success'] == true && response['data'] is List) {
      _todayTasks
        ..clear()
        ..addAll(
          (response['data'] as List).map((item) {
            final map = item is Map ? item : <String, dynamic>{};
            return TaskItem(
              id: '${map['id'] ?? ''}',
              title: map['title']?.toString() ?? '',
              isCompleted: map['is_completed'] == true,
            );
          }),
        );
      notifyListeners();

      // Check for milestone notifications after fetching tasks
      final completed = _todayTasks.where((t) => t.isCompleted).length;
      final total = _todayTasks.length;
      final progressRatio = total > 0 ? completed / total : 0.0;
      checkMilestoneNotifications(progressRatio);
    }
  }

  void toggleTask(String id) {
    final index = _todayTasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      _todayTasks[index].isCompleted = !_todayTasks[index].isCompleted;
      if (_todayTasks[index].isCompleted) {
        incrementDailyActivity();
      }
      final todoId = int.tryParse(id);
      if (todoId != null) {
        ApiService.updateTodo(
          id: todoId,
          isCompleted: _todayTasks[index].isCompleted,
        );
      }
      notifyListeners();

      // Check for milestone notifications after task toggle
      final completed = _todayTasks.where((t) => t.isCompleted).length;
      final total = _todayTasks.length;
      final progressRatio = total > 0 ? completed / total : 0.0;
      checkMilestoneNotifications(progressRatio);
    }
  }

  void addTask(String title) async {
    if (title.trim().isEmpty) return;
    final response = await ApiService.addTodo(title.trim());
    if (response['success'] == true) {
      await fetchTodos();
    } else {
      _todayTasks.add(
        TaskItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: title.trim(),
          isCompleted: false,
        ),
      );
      notifyListeners();
    }
  }

  void deleteTask(String id) {
    final todoId = int.tryParse(id);
    _todayTasks.removeWhere((task) => task.id == id);
    notifyListeners();
    if (todoId != null) {
      ApiService.deleteTodo(todoId);
    }
  }

  // Daily Goals Milestone Notifications
  final Set<int> _notifiedMilestones = {};
  Set<int> get notifiedMilestones => _notifiedMilestones;
  String? _lastDailyGoalsReset;

  void _checkAndResetDailyGoals() {
    final today = _getTodayDateString();
    if (_lastDailyGoalsReset != today) {
      _lastDailyGoalsReset = today;
      _notifiedMilestones.clear();
      _persistDailyGoalsReset();
    }
  }

  Future<void> _persistDailyGoalsReset() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'daily_goals_last_reset',
        _lastDailyGoalsReset ?? '',
      );
      await prefs.setStringList(
        'daily_goals_notified_milestones',
        _notifiedMilestones.map((e) => e.toString()).toList(),
      );
    } catch (e) {
      print('Error persisting daily goals reset: $e');
    }
  }

  Future<void> restoreDailyGoalsState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _lastDailyGoalsReset = prefs.getString('daily_goals_last_reset');
      final milestonesStr =
          prefs.getStringList('daily_goals_notified_milestones') ?? [];
      _notifiedMilestones.clear();
      for (final m in milestonesStr) {
        final val = int.tryParse(m);
        if (val != null) _notifiedMilestones.add(val);
      }
      _checkAndResetDailyGoals();
    } catch (e) {
      print('Error restoring daily goals state: $e');
    }
  }

  void checkMilestoneNotifications(double progressRatio) {
    _checkAndResetDailyGoals();

    final percentage = (progressRatio * 100).round();
    final milestones = [25, 50, 75, 100];

    for (final milestone in milestones) {
      if (percentage >= milestone && !_notifiedMilestones.contains(milestone)) {
        _notifiedMilestones.add(milestone);
        _persistDailyGoalsReset();

        // Trigger notification via NotificationService
        NotificationService().showMilestoneNotification(milestone);
      }
    }
  }

  static const String _countdownPrefsKey = 'exam_countdowns';

  // Countdown Timers for Medical Exams
  final List<Map<String, dynamic>> _examCountdowns = _defaultCountdowns();

  static List<Map<String, dynamic>> _defaultCountdowns() => [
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

  int _daysUntil(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return date.difference(today).inDays.clamp(1, 365);
  }

  Future<void> addExamCountdown(String name, DateTime date, Color color) async {
    _examCountdowns.add({
      'name': name,
      'date': date,
      'color': color,
      'totalDays': _daysUntil(date),
    });
    notifyListeners();
    try {
      await saveCountdowns();
    } catch (e) {
      print('Error persisting countdown: $e');
    }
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

  Future<void> fetchHeatmap() async {
    final response = await ApiService.getHeatmap();
    Map<String, dynamic>? activityMap;
    if (response['success'] == true && response['data'] is Map) {
      activityMap = Map<String, dynamic>.from(response['data']);
    } else if (response is Map && response['activity'] is Map) {
      activityMap = Map<String, dynamic>.from(response);
    }
    if (activityMap == null) return;
    final activity = activityMap['activity'];
    if (activity is! Map) return;
    _studyActivity.clear();
    activity.forEach((key, value) {
      _studyActivity[key.toString()] = int.tryParse(value.toString()) ?? 0;
    });
    notifyListeners();
  }

  // Streak State
  int _currentStreak = 0;
  int get currentStreak => _currentStreak;
  int _longestStreak = 0;
  int get longestStreak => _longestStreak;
  String? _lastActivityDate;
  String? get lastActivityDate => _lastActivityDate;

  Future<void> fetchStreak() async {
    try {
      final response = await ApiService.getStreak();
      if (response['success'] == true && response['data'] is Map) {
        final data = response['data'] as Map<String, dynamic>;
        // Backend returns { success: true, data: { current_streak, ... } }
        // ApiService wraps it as { success: true, data: { success: true, data: {...} } }
        final streakData = data['data'] is Map
            ? data['data'] as Map<String, dynamic>
            : data;
        _currentStreak = (streakData['current_streak'] as num?)?.toInt() ?? 0;
        _longestStreak = (streakData['longest_streak'] as num?)?.toInt() ?? 0;
        _lastActivityDate = streakData['last_activity_date'] as String?;
        notifyListeners();
      }
    } catch (e) {
      // Silently fail - don't crash HomeScreen
      print('Error fetching streak: $e');
    }
  }

  String _getTodayDateString() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  // Reset methods for Settings screen
  Future<void> resetHeatmap() async {
    _studyActivity.clear();
    await fetchHeatmap();
  }

  Future<void> resetBookmarks() async {
    _homeBookmarks.clear();
    await fetchHomeBookmarks();
  }

  Future<void> resetStreak() async {
    _currentStreak = 0;
    _longestStreak = 0;
    _lastActivityDate = null;
    await fetchStreak();
  }

  Future<void> resetCountdown() async {
    _examCountdowns
      ..clear()
      ..addAll(_defaultCountdowns());
    notifyListeners();
    try {
      await saveCountdowns();
    } catch (e) {
      print('Error persisting countdown reset: $e');
    }
  }

  void _resetCountdownDefaults() {
    _examCountdowns
      ..clear()
      ..addAll(_defaultCountdowns());
  }

  Future<void> saveCountdowns() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _examCountdowns.map((e) {
      return {
        'name': e['name']?.toString() ?? '',
        'date': (e['date'] as DateTime).toIso8601String(),
        'color': (e['color'] as Color).toARGB32(),
        'totalDays': (e['totalDays'] is int ? e['totalDays'] as int : 0),
      };
    }).toList();
    await prefs.setString(_countdownPrefsKey, jsonEncode(encoded));
  }

  Future<void> loadCountdowns() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_countdownPrefsKey);
      if (raw == null || raw.isEmpty) {
        _resetCountdownDefaults();
        notifyListeners();
        return;
      }
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        _resetCountdownDefaults();
        notifyListeners();
        return;
      }
      final loaded = <Map<String, dynamic>>[];
      for (final item in decoded) {
        if (item is! Map<String, dynamic>) continue;
        final name = item['name']?.toString();
        if (name == null || name.isEmpty) continue;
        DateTime date;
        try {
          date = DateTime.parse(item['date']?.toString() ?? '');
        } catch (_) {
          continue;
        }
        final colorInt =
            int.tryParse(item['color']?.toString() ?? '') ?? 0xFFFFFFFF;
        loaded.add({
          'name': name,
          'date': date,
          'color': Color(colorInt),
          'totalDays': _daysUntil(date),
        });
      }
      _examCountdowns
        ..clear()
        ..addAll(loaded.isNotEmpty ? loaded : _defaultCountdowns());
      notifyListeners();
    } catch (e) {
      print('Error loading countdowns: $e');
      _resetCountdownDefaults();
      notifyListeners();
    }
  }

  // Question Database
  final List<Question> _questions = [];
  List<Question> get questions => _questions;
  List<Question> get bookmarkedQuestions =>
      _questions.where((q) => q.isBookmarked).toList();

  // Subjects/Chapters/Topics from API
  List<SubjectModel> _subjects = [];
  List<SubjectModel> get subjects => _subjects;

  Map<int, List<ChapterModel>> _chaptersBySubject = {};
  Map<int, List<TopicModel>> _topicsByChapter = {};

  bool _isLoadingSubjects = false;
  bool get isLoadingSubjects => _isLoadingSubjects;

  bool _isLoadingChapters = false;
  bool get isLoadingChapters => _isLoadingChapters;

  bool _isLoadingTopics = false;
  bool get isLoadingTopics => _isLoadingTopics;

  String? _subjectsError;
  String? get subjectsError => _subjectsError;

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

  void toggleBookmark(String questionId, {int? attemptId}) {
    final index = _questions.indexWhere((q) => q.id == questionId);
    final activeIndex = _activeTestQuestions.indexWhere(
      (q) => q.id == questionId,
    );

    // Also find in homeBookmarks for optimistic update
    final homeBookmarkIndex = _homeBookmarks.indexWhere(
      (q) => (q['question_id']?.toString() ?? '') == questionId,
    );

    // Store previous state for potential rollback
    final previousQuestionBookmark = index != -1
        ? _questions[index].isBookmarked
        : null;
    final previousActiveBookmark = activeIndex != -1
        ? _activeTestQuestions[activeIndex].isBookmarked
        : null;
    final previousHomeBookmark = homeBookmarkIndex != -1
        ? Map<String, dynamic>.from(_homeBookmarks[homeBookmarkIndex])
        : null;

    // Optimistically update local state
    if (index != -1) {
      _questions[index] = _questions[index].copyWith(
        isBookmarked: !_questions[index].isBookmarked,
      );
    }
    if (activeIndex != -1) {
      _activeTestQuestions[activeIndex] = _activeTestQuestions[activeIndex]
          .copyWith(
            isBookmarked: !_activeTestQuestions[activeIndex].isBookmarked,
          );
    }
    if (homeBookmarkIndex != -1) {
      final updatedBookmark = Map<String, dynamic>.from(
        _homeBookmarks[homeBookmarkIndex],
      );
      updatedBookmark['is_bookmarked'] =
          !(updatedBookmark['is_bookmarked'] == true);
      _homeBookmarks[homeBookmarkIndex] = updatedBookmark;
    }
    notifyListeners();

    final bool newBookmarkedState = activeIndex != -1
        ? _activeTestQuestions[activeIndex].isBookmarked
        : (index != -1 ? _questions[index].isBookmarked : false);

    _syncBookmarkWithBackend(
      questionId,
      newBookmarkedState,
      attemptId: attemptId,
      onFailure: () {
        // Rollback on failure
        if (index != -1 && previousQuestionBookmark != null) {
          _questions[index] = _questions[index].copyWith(
            isBookmarked: previousQuestionBookmark,
          );
        }
        if (activeIndex != -1 && previousActiveBookmark != null) {
          _activeTestQuestions[activeIndex] = _activeTestQuestions[activeIndex]
              .copyWith(isBookmarked: previousActiveBookmark);
        }
        if (homeBookmarkIndex != -1 && previousHomeBookmark != null) {
          _homeBookmarks[homeBookmarkIndex] = previousHomeBookmark;
        }
        notifyListeners();
      },
    );
  }

  Future<void> _syncBookmarkWithBackend(
    String questionId,
    bool isBookmarked, {
    int? attemptId,
    VoidCallback? onFailure,
  }) async {
    final effectiveAttemptId = attemptId ?? _activeAttemptId;
    if (effectiveAttemptId == null) {
      print('No attempt ID available for bookmark sync');
      onFailure?.call();
      return;
    }

    try {
      print(
        'Syncing bookmark: questionId=$questionId, attemptId=$effectiveAttemptId, isBookmarked=$isBookmarked',
      );
      final response = await ApiService.toggleBookmark(
        attemptId: effectiveAttemptId,
        questionId: int.tryParse(questionId) ?? 0,
        isBookmarked: isBookmarked,
      );
      print('Bookmark sync response: $response');

      if (response['success'] == true) {
        // Refresh home bookmarks after successful sync
        await fetchHomeBookmarks();
      } else {
        print('Bookmark sync failed: ${response['error']}');
        onFailure?.call();
      }
    } catch (e) {
      print('Failed to sync bookmark: $e');
      onFailure?.call();
    }
  }

  // Custom Test Builder State - now using API data
  List<String> selectedSubjects = [];
  List<String> selectedExams = []; // Multi-select for exam types
  List<int> selectedYears = []; // Multi-select for years (YearModel IDs)
  int selectedQuestionCount = 10;
  int selectedTimeMinutes = 15;
  String selectedExamType = 'custom'; // 'mini', 'grand', or 'custom'
  String?
  selectedExamCategory; // Single category filter: NEET PG, INI-CET, FMGE, UPSC CMS

  // Selected subject/chapter/topic IDs for API calls
  int? selectedSubjectId;
  int? selectedChapterId;
  int? selectedTopicId;

  // For backward compatibility with existing UI
  String? selectedCustomSubject;
  String? selectedCustomChapter;
  String? selectedCustomTopic;

  void updateCustomSubject(String? subject) {
    selectedCustomSubject = subject;
    selectedCustomChapter = null;
    selectedCustomTopic = null;
    selectedSubjectId = null;
    selectedChapterId = null;
    selectedTopicId = null;
    // Find subject ID if we have subjects loaded
    if (subject != null) {
      final subj = _subjects.firstWhere(
        (s) => s.name == subject,
        orElse: () => SubjectModel(id: 0, name: ''),
      );
      if (subj.id != 0) {
        selectedSubjectId = subj.id;
        // Load chapters for this subject
        loadChapters(subj.id);
      }
    }
    notifyListeners();
  }

  void updateCustomChapter(String? chapter) {
    selectedCustomChapter = chapter;
    selectedCustomTopic = null;
    selectedChapterId = null;
    selectedTopicId = null;
    if (chapter != null && selectedSubjectId != null) {
      final chapters = _chaptersBySubject[selectedSubjectId!] ?? [];
      final ch = chapters.firstWhere(
        (c) => c.name == chapter,
        orElse: () => ChapterModel(id: 0, name: ''),
      );
      if (ch.id != 0) {
        selectedChapterId = ch.id;
        // Load topics for this chapter
        loadTopics(ch.id);
      }
    }
    notifyListeners();
  }

  void updateCustomTopic(String? topic) {
    selectedCustomTopic = topic;
    selectedTopicId = null;
    if (topic != null && selectedChapterId != null) {
      final topics = _topicsByChapter[selectedChapterId!] ?? [];
      final t = topics.firstWhere(
        (t) => t.name == topic,
        orElse: () => TopicModel(id: 0, name: ''),
      );
      if (t.id != 0) selectedTopicId = t.id;
    }
    notifyListeners();
  }

  void setSubjectId(int? subjectId) {
    selectedSubjectId = subjectId;
    selectedChapterId = null;
    selectedTopicId = null;
    selectedCustomSubject = null;
    selectedCustomChapter = null;
    selectedCustomTopic = null;
    if (subjectId != null) {
      final subj = _subjects.firstWhere(
        (s) => s.id == subjectId,
        orElse: () => SubjectModel(id: 0, name: ''),
      );
      if (subj.id != 0) selectedCustomSubject = subj.name;
    }
    notifyListeners();
  }

  void setChapterId(int? chapterId) {
    selectedChapterId = chapterId;
    selectedTopicId = null;
    selectedCustomChapter = null;
    selectedCustomTopic = null;
    if (chapterId != null && selectedSubjectId != null) {
      final chapters = _chaptersBySubject[selectedSubjectId!] ?? [];
      final ch = chapters.firstWhere(
        (c) => c.id == chapterId,
        orElse: () => ChapterModel(id: 0, name: ''),
      );
      if (ch.id != 0) selectedCustomChapter = ch.name;
    }
    notifyListeners();
  }

  void setTopicId(int? topicId) {
    selectedTopicId = topicId;
    selectedCustomTopic = null;
    if (topicId != null && selectedChapterId != null) {
      final topics = _topicsByChapter[selectedChapterId!] ?? [];
      final t = topics.firstWhere(
        (t) => t.id == topicId,
        orElse: () => TopicModel(id: 0, name: ''),
      );
      if (t.id != 0) selectedCustomTopic = t.name;
    }
    notifyListeners();
  }

  void toggleSubjectSelection(String subject) {
    if (selectedSubjects.contains(subject)) {
      selectedSubjects.remove(subject);
    } else {
      selectedSubjects.add(subject);
    }
    notifyListeners();
  }

  void toggleExamSelection(String exam) {
    if (selectedExams.contains(exam)) {
      selectedExams.remove(exam);
    } else {
      selectedExams.add(exam);
    }
    notifyListeners();
  }

  void setExamType(String type) {
    selectedExamType = type;
    // Auto-set question count and duration based on exam type
    if (type == 'mini') {
      selectedQuestionCount = 20;
      selectedTimeMinutes = 25;
    } else if (type == 'grand') {
      selectedQuestionCount = 50;
      selectedTimeMinutes = 60;
    } else {
      // custom - keep current values or defaults
      if (selectedQuestionCount == 20 && selectedTimeMinutes == 25) {
        selectedQuestionCount = 10;
        selectedTimeMinutes = 15;
      }
    }
    notifyListeners();
  }

  void setSelectedExamCategory(String? category) {
    selectedExamCategory = category;
    notifyListeners();
  }

  void toggleYearSelection(int yearId) {
    if (selectedYears.contains(yearId)) {
      selectedYears.remove(yearId);
    } else {
      selectedYears.add(yearId);
    }
    notifyListeners();
  }

  void clearAllFilters() {
    selectedSubjects.clear();
    selectedExams.clear();
    selectedYears.clear();
    selectedSubjectId = null;
    selectedChapterId = null;
    selectedTopicId = null;
    selectedCustomSubject = null;
    selectedCustomChapter = null;
    selectedCustomTopic = null;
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

  // API methods to fetch subjects, chapters, topics
  Future<void> loadSubjects() async {
    // Don't set loading state and notify here - defer to after async work starts
    // This avoids notifyListeners during build phase
    _isLoadingSubjects = true;
    _subjectsError = null;
    // NOTE: Not calling notifyListeners() here to avoid build phase issues
    // The loading state will be reflected after the first async gap

    try {
      final response = await ApiService.getSubjects();
      if (response['success']) {
        final List data = response['data'];
        print(
          'loadSubjects: raw data length=${data.length}, first=${data.isNotEmpty ? data[0] : 'empty'}',
        );
        final parsedSubjects = data
            .map((json) => SubjectModel.fromJson(json))
            .toList();
        print('loadSubjects: parsed subjects length=${parsedSubjects.length}');
        _subjects = parsedSubjects;
      } else {
        _subjectsError = response['error'].toString();
      }
    } catch (e) {
      _subjectsError = e.toString();
    } finally {
      _isLoadingSubjects = false;
      notifyListeners();
    }
  }

  Future<void> loadChapters(int subjectId) async {
    if (_chaptersBySubject.containsKey(subjectId)) {
      // Already loaded, just notify to update UI
      notifyListeners();
      return;
    }

    _isLoadingChapters = true;
    // NOTE: Not calling notifyListeners() here to avoid build phase issues

    try {
      final response = await ApiService.getChapters(subjectId);
      if (response['success']) {
        final List data = response['data'];
        _chaptersBySubject[subjectId] = data
            .map((json) => ChapterModel.fromJson(json))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      print('Error loading chapters: $e');
    } finally {
      _isLoadingChapters = false;
      notifyListeners();
    }
  }

  Future<void> loadTopics(int chapterId) async {
    if (_topicsByChapter.containsKey(chapterId)) {
      // Already loaded, just notify to update UI
      notifyListeners();
      return;
    }

    _isLoadingTopics = true;
    // NOTE: Not calling notifyListeners() here to avoid build phase issues

    try {
      final response = await ApiService.getTopics(chapterId);
      if (response['success']) {
        final List data = response['data'];
        _topicsByChapter[chapterId] = data
            .map((json) => TopicModel.fromJson(json))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      print('Error loading topics: $e');
    } finally {
      _isLoadingTopics = false;
      notifyListeners();
    }
  }

  // Registration metadata loading methods
  Future<void> loadRegistrationMetadata() async {
    _isLoadingRegistrationMetadata = true;
    _registrationMetadataError = null;
    // NOTE: Not calling notifyListeners() here to avoid build phase issues

    try {
      // Load states
      print('Loading states...');
      final statesResponse = await ApiService.getStates();
      if (statesResponse['success']) {
        final List data = statesResponse['data'];
        print(
          'loadRegistrationMetadata: states raw data length=${data.length}, first=${data.isNotEmpty ? data[0] : 'empty'}',
        );
        _states.clear();
        final parsedStates = data
            .map((json) => StateModel.fromJson(json))
            .toList();
        print(
          'loadRegistrationMetadata: parsed states length=${parsedStates.length}',
        );
        _states.addAll(parsedStates);
        print('Loaded ${_states.length} states');
      } else {
        print('Failed to load states: ${statesResponse['error']}');
      }

      // Load years
      print('Loading years...');
      final yearsResponse = await ApiService.getYears();
      if (yearsResponse['success']) {
        final List data = yearsResponse['data'];
        print(
          'loadRegistrationMetadata: years raw data length=${data.length}, first=${data.isNotEmpty ? data[0] : 'empty'}',
        );
        _years.clear();
        final parsedYears = data
            .map((json) => YearModel.fromJson(json))
            .toList();
        print(
          'loadRegistrationMetadata: parsed years length=${parsedYears.length}',
        );
        _years.addAll(parsedYears);
        print('Loaded ${_years.length} years');
      } else {
        print('Failed to load years: ${yearsResponse['error']}');
      }
    } catch (e) {
      _registrationMetadataError = e.toString();
      print('Error loading registration metadata: $e');
    } finally {
      _isLoadingRegistrationMetadata = false;
      notifyListeners();
    }
  }

  Future<void> loadUniversitiesForState(int stateId) async {
    print('Loading universities for stateId: $stateId');
    try {
      final response = await ApiService.getUniversities(stateId: stateId);
      if (response['success']) {
        final List data = response['data'];
        _universities.clear();
        _universities.addAll(
          data.map((json) => UniversityModel.fromJson(json)).toList(),
        );
        print(
          'Loaded ${_universities.length} universities for stateId: $stateId',
        );
        notifyListeners();
      } else {
        print('Failed to load universities: ${response['error']}');
      }
    } catch (e) {
      print('Error loading universities: $e');
    }
  }

  Future<void> loadCollegesForUniversity(int universityId) async {
    print('Loading colleges for universityId: $universityId');
    try {
      final response = await ApiService.getColleges(universityId: universityId);
      if (response['success']) {
        final List data = response['data'];
        _colleges.clear();
        _colleges.addAll(
          data.map((json) => CollegeModel.fromJson(json)).toList(),
        );
        print(
          'Loaded ${_colleges.length} colleges for universityId: $universityId',
        );
        notifyListeners();
      } else {
        print('Failed to load colleges: ${response['error']}');
      }
    } catch (e) {
      print('Error loading colleges: $e');
    }
  }

  // Helper getters for UI
  List<ChapterModel> getChaptersForSubject(int subjectId) {
    return _chaptersBySubject[subjectId] ?? [];
  }

  List<TopicModel> getTopicsForChapter(int chapterId) {
    return _topicsByChapter[chapterId] ?? [];
  }

  // Subject names list for backward compatibility (derived from API data)
  List<String> get availableSubjects => _subjects.map((s) => s.name).toList();

  // Available exams (derived from question data / categories)
  static const List<String> availableExams = [
    'NEET PG',
    'INI-CET',
    'FMGE',
    'UPSC CMS',
  ];

  // Active Test Execution State
  int? _activeExamId;
  int? get activeExamId => _activeExamId;

  int? _activeAttemptId;
  int? get activeAttemptId => _activeAttemptId;
  bool _isPyqSession = false;

  List<Question> _activeTestQuestions = [];
  List<Question> get activeTestQuestions => _activeTestQuestions;
  int _activeTestCurrentIndex = 0;
  int get activeTestCurrentIndex => _activeTestCurrentIndex;

  // Maps question index in active test to user's selected option index
  final Map<int, int> _activeTestAnswers = {};
  Map<int, int> get activeTestAnswers => _activeTestAnswers;

  // Track question indices marked as "guess"
  final Set<int> _activeTestGuesses = {};
  Set<int> get activeTestGuesses => _activeTestGuesses;

  // Track question indices marked for review
  final Set<int> _activeTestReviewed = {};
  Set<int> get activeTestReviewed => _activeTestReviewed;

  // Time tracking per question
  final Map<int, DateTime> _questionStartTimes =
      {}; // When question was first shown
  final Map<int, int> _questionAnsweringTimes = {}; // Seconds spent answering
  final Map<int, int> _questionReviewingTimes = {}; // Seconds spent reviewing

  bool _isActiveTestRunning = false;
  bool get isActiveTestRunning => _isActiveTestRunning;

  Future<void> toggleGuessAnswer(int questionIndex) async {
    if (!_isActiveTestRunning) return;

    final question = _activeTestQuestions[questionIndex];
    final newGuessState = !question.isGuessed;

    // Optimistically update local state
    _activeTestQuestions[questionIndex] = question.copyWith(
      isGuessed: newGuessState,
    );

    if (newGuessState) {
      _activeTestGuesses.add(questionIndex);
    } else {
      _activeTestGuesses.remove(questionIndex);
    }

    notifyListeners();

    // Persist to backend
    if (_activeAttemptId != null) {
      final questionId = int.tryParse(question.id) ?? 0;
      if (questionId > 0) {
        try {
          final response = await ApiService.guessAnswer(
            attemptId: _activeAttemptId!,
            questionId: questionId,
          );
          if (response['success'] != true) {
            // Rollback on failure
            _activeTestQuestions[questionIndex] = question.copyWith(
              isGuessed: !newGuessState,
            );
            if (newGuessState) {
              _activeTestGuesses.remove(questionIndex);
            } else {
              _activeTestGuesses.add(questionIndex);
            }
            notifyListeners();
            print(
              '🔴 GUESS API: Failed to toggle guess - ${response['error']}',
            );
          } else {
            // Sync with server response
            final serverGuessState =
                response['data']?['is_guess'] ?? newGuessState;
            if (serverGuessState != newGuessState) {
              _activeTestQuestions[questionIndex] = question.copyWith(
                isGuessed: serverGuessState,
              );
              if (serverGuessState) {
                _activeTestGuesses.add(questionIndex);
              } else {
                _activeTestGuesses.remove(questionIndex);
              }
              notifyListeners();
            }
            print(
              '🟢 GUESS API: Toggled guess for question $questionId to $serverGuessState',
            );
          }
        } catch (e) {
          // Rollback on exception
          _activeTestQuestions[questionIndex] = question.copyWith(
            isGuessed: !newGuessState,
          );
          if (newGuessState) {
            _activeTestGuesses.remove(questionIndex);
          } else {
            _activeTestGuesses.add(questionIndex);
          }
          notifyListeners();
          print('🔴 GUESS API: Exception - $e');
        }
      }
    }
  }

  Future<Map<String, dynamic>> startCustomTest() async {
    print(
      '🔵 startCustomTest: selectedQuestionCount=$selectedQuestionCount, examType=$selectedExamType, selectedSubjects=$selectedSubjects, subjectId=$selectedSubjectId, chapterId=$selectedChapterId, topicId=$selectedTopicId',
    );
    // For mini and grand, use their dedicated endpoints
    if (selectedExamType == 'mini') {
      final success = await startMiniTest();
      return {'success': success};
    } else if (selectedExamType == 'grand') {
      final success = await startGrandTest(
        selectedQuestionCount,
        selectedTimeMinutes,
      );
      return {'success': success};
    }

    // Custom test - use generate-exam endpoint with exam_type=custom
    // Convert selected subject names to IDs
    List<int>? subjectIds;
    if (selectedSubjects.isNotEmpty) {
      subjectIds = _subjects
          .where((s) => selectedSubjects.contains(s.name))
          .map((s) => s.id)
          .toList();
    }

    final response = await ApiService.generateTest(
      count: selectedQuestionCount,
      duration: selectedTimeMinutes,
      examType: 'custom',
      subjectIds: subjectIds,
      chapterIds: selectedChapterId != null ? [selectedChapterId!] : null,
      topicIds: selectedTopicId != null ? [selectedTopicId!] : null,
      examNames: selectedExamCategory != null ? [selectedExamCategory!] : null,
    );

    if (response['success']) {
      final data = response['data'];
      if (data is! Map) {
        return {'success': false, 'error': 'Invalid test response'};
      }
      print('🟢 startCustomTest: data type=${data.runtimeType}, data=$data');
      _activeExamId = data['exam_id'];
      _activeAttemptId = data['attempt_id'];
      _isPyqSession = false;
      final questionsList = data['questions'] as List?;
      print('🟢 startCustomTest: questionsList=$questionsList');
      if (questionsList == null || questionsList.isEmpty) {
        print('🔴 startCustomTest: No questions received from backend');
        return {'success': false, 'error': 'No questions generated'};
      }
      print(
        '🟢 startCustomTest: Received ${questionsList.length} questions from backend',
      );

      _activeTestQuestions = questionsList.map((q) {
        final optionsMap = q['options'] as Map<String, dynamic>? ?? {};
        // Determine correct option index from correct_answer
        int correctIndex = 0;
        final correctAnswer = q['correct_answer'] as String?;
        if (correctAnswer != null && correctAnswer.isNotEmpty) {
          correctIndex = correctAnswer.codeUnitAt(0) - 65; // A=0, B=1, C=2, D=3
          if (correctIndex < 0 || correctIndex > 3) correctIndex = 0;
        }

        return Question(
          id: q['id'].toString(),
          category: q['exam_name'] ?? 'Custom Test',
          subject: q['subject'] ?? selectedCustomSubject ?? 'Mixed',
          chapter: q['chapter'] ?? '',
          topic: q['topic'] ?? '',
          vignette: q['question'] ?? '',
          questionImage: q['question_image'],
          options: [
            OptionModel(text: optionsMap['A'] ?? ''),
            OptionModel(text: optionsMap['B'] ?? ''),
            OptionModel(text: optionsMap['C'] ?? ''),
            OptionModel(text: optionsMap['D'] ?? ''),
          ],
          correctOptionIndex: correctIndex,
          explanation: q['explanation'] ?? '',
          explanationImage: q['answer_image']?.toString(),
          highYieldFacts: [],
          isGuessed: false,
          isMarkedForReview: false,
          year: q['year'],
          session: q['session'],
          tablesFlowcharts: q['tables_flowcharts'],
          isImportant: q['is_important'] ?? false,
        );
      }).toList();

      _activeTestCurrentIndex = 0;
      _activeTestAnswers.clear();
      _activeTestGuesses.clear();
      _activeTestReviewed.clear();
      _questionStartTimes.clear();
      _questionAnsweringTimes.clear();
      _questionReviewingTimes.clear();
      _timerSecondsRemaining.value = selectedTimeMinutes * 60;
      _isActiveTestRunning = true;
      _startNewQuestion(); // Start timer for first question
      notifyListeners();

      print(
        '🟢 CUSTOM TEST: started attempt=$_activeAttemptId questions=${_activeTestQuestions.length}',
      );
      return {'success': true};
    } else {
      print('🔴 Failed to generate test: ${response['error']}');
      return {
        'success': false,
        'error': ApiService.errorMessage(
          response['error'],
          'Failed to generate test',
        ),
      };
    }
  }

  Future<Map<String, dynamic>> startRetestTest({
    required List<int> subjectIds,
    required int count,
    required int duration,
    int? originalAttemptId,
    String? mode,
  }) async {
    print(
      '🔵 startRetestTest: subjectIds=$subjectIds, count=$count, duration=$duration, mode=$mode, originalAttemptId=$originalAttemptId',
    );

    final isWrongAnswersRetest = mode == 'wrong';

    Map<String, dynamic>? data;
    List<dynamic> rawQuestions;
    dynamic examId;
    dynamic attemptId;

    if (isWrongAnswersRetest) {
      if (originalAttemptId == null) {
        return {
          'success': false,
          'error': 'Original attempt ID is required for wrong-answer retest.',
        };
      }
      final response = await ApiService.reattemptWrongQuestions(
        originalAttemptId!,
      );

      if (resultIsFailure(response)) {
        return response;
      }

      data = resultData(response);
      if (data == null) {
        return {'success': false, 'error': 'Invalid test response'};
      }

      print('🟢 startRetestTest: data=$data');

      final questionsValue = isWrongAnswersRetest
          ? data['wrong_questions']
          : data['questions'];
      if (questionsValue == null || questionsValue is! List) {
        print(
          '🔴 startRetestTest: No questions received. '
          'Available keys=${data.keys.toList()}',
        );
        return {
          'success': false,
          'error': 'No questions received from backend',
        };
      }
      rawQuestions = questionsValue as List<dynamic>;

      examId = data['exam_id'];
      attemptId = data['attempt_id'];
    } else {
      // All / Guessed modes: create a new backend-scored attempt via retest-exam.
      if (originalAttemptId == null || mode == null) {
        return {
          'success': false,
          'error':
              'Original attempt ID and mode are required for $mode retest.',
        };
      }

      final response = await ApiService.retestExam(
        originalAttemptId: originalAttemptId,
        mode: mode,
        duration: duration,
      );

      if (resultIsFailure(response)) {
        return response;
      }

      data = resultData(response);
      if (data == null) {
        return {'success': false, 'error': 'Invalid test response'};
      }

      print('🟢 startRetestTest: data=$data');

      final questionsValue = data['questions'];
      if (questionsValue == null || questionsValue is! List) {
        print(
          '🔴 startRetestTest: No questions received. '
          'Available keys=${data.keys.toList()}',
        );
        return {
          'success': false,
          'error': 'No questions received from backend',
        };
      }
      rawQuestions = questionsValue as List<dynamic>;

      examId = data['exam_id'];
      attemptId = data['attempt_id'];
    }

    print('🟢 startRetestTest: Received ${rawQuestions.length} questions');

    final questionsList = rawQuestions;

    _activeExamId = examId;
    _activeAttemptId = attemptId;

    _isPyqSession = false;

    _activeTestQuestions = questionsList.map<Question>((item) {
      final q = Map<String, dynamic>.from(item as Map);

      final rawOptions = q['options'];
      final optionsMap = rawOptions is Map
          ? Map<String, dynamic>.from(rawOptions)
          : <String, dynamic>{};

      int correctIndex = -1;
      final correctAnswer = q['correct_answer']?.toString();

      if (correctAnswer != null && correctAnswer.isNotEmpty) {
        correctIndex = correctAnswer.codeUnitAt(0) - 65;
        if (correctIndex < 0 || correctIndex > 3) {
          correctIndex = -1;
        }
      }

      final questionId = q['id'] ?? q['question_id'] ?? '';

      return Question(
        id: questionId.toString(),
        category: q['exam_name'] ?? data?['exam'] ?? 'Retest',
        subject: q['subject'] ?? 'Mixed',
        chapter: q['chapter'] ?? '',
        topic: q['topic'] ?? '',
        vignette: q['question'] ?? '',
        questionImage: q['question_image'],
        options: [
          OptionModel(text: optionsMap['A']?.toString() ?? ''),
          OptionModel(text: optionsMap['B']?.toString() ?? ''),
          OptionModel(text: optionsMap['C']?.toString() ?? ''),
          OptionModel(text: optionsMap['D']?.toString() ?? ''),
        ],
        correctOptionIndex: correctIndex,
        explanation: q['explanation'] ?? '',
        highYieldFacts: [],
        isGuessed: false,
        isMarkedForReview: false,
        year: q['year'],
        session: q['session'],
        tablesFlowcharts: q['tables_flowcharts'],
        isImportant: q['is_important'] ?? false,
      );
    }).toList();

    _activeTestCurrentIndex = 0;
    _activeTestAnswers.clear();
    _activeTestGuesses.clear();
    _activeTestReviewed.clear();
    _questionStartTimes.clear();
    _questionAnsweringTimes.clear();
    _questionReviewingTimes.clear();

    _timerSecondsRemaining.value = duration * 60;
    _isActiveTestRunning = true;
    _startNewQuestion();
    notifyListeners();

    print(
      '🟢 RETEST: started attempt=$_activeAttemptId '
      'mode=$mode questions=${_activeTestQuestions.length}',
    );

    return {'success': true};
  }

  bool resultIsFailure(Map<String, dynamic> response) {
    return response['success'] != true;
  }

  Map<String, dynamic>? resultData(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is! Map) return null;
    if (data['success'] == false) return null;
    if (data['data'] is Map)
      return Map<String, dynamic>.from(data['data'] as Map);
    return Map<String, dynamic>.from(data);
  }

  Future<bool> startGrandTest(int count, int durationMins) async {
    final response = await ApiService.startGrandTest(
      count: count,
      duration: durationMins,
    );

    if (response['success'] == true && response['data'] is Map) {
      final data = response['data'] as Map;
      _activeExamId = data['exam_id'];
      _activeAttemptId = data['attempt_id'];
      _isPyqSession = false;
      final questionsList = data['questions'] as List? ?? [];
      if (questionsList.isEmpty) {
        lastError = 'No questions generated for grand test';
        return false;
      }

      _activeTestQuestions = questionsList.map((q) {
        final optionsMap = q['options'] as Map<String, dynamic>? ?? {};
        // Determine correct option index from correct_answer
        int correctIndex = 0;
        final correctAnswer = q['correct_answer'] as String?;
        if (correctAnswer != null && correctAnswer.isNotEmpty) {
          correctIndex = correctAnswer.codeUnitAt(0) - 65; // A=0, B=1, C=2, D=3
          if (correctIndex < 0 || correctIndex > 3) correctIndex = 0;
        }

        return Question(
          id: q['id'].toString(),
          category: q['exam_name'] ?? 'Grand Test',
          subject: q['subject'] ?? 'Mixed',
          chapter: q['chapter'] ?? '',
          topic: q['topic'] ?? '',
          vignette: q['question'] ?? '',
          questionImage: q['question_image'],
          options: [
            OptionModel(text: optionsMap['A'] ?? ''),
            OptionModel(text: optionsMap['B'] ?? ''),
            OptionModel(text: optionsMap['C'] ?? ''),
            OptionModel(text: optionsMap['D'] ?? ''),
          ],
          correctOptionIndex: correctIndex,
          explanation: q['explanation'] ?? '',
          explanationImage: q['answer_image']?.toString(),
          highYieldFacts: [],
          isGuessed: false,
          isMarkedForReview: false,
          year: q['year'],
          session: q['session'],
          tablesFlowcharts: q['tables_flowcharts'],
          isImportant: q['is_important'] ?? false,
        );
      }).toList();

      _activeTestCurrentIndex = 0;
      _activeTestAnswers.clear();
      _activeTestGuesses.clear();
      _activeTestReviewed.clear();
      _questionStartTimes.clear();
      _questionAnsweringTimes.clear();
      _questionReviewingTimes.clear();
      _timerSecondsRemaining.value = durationMins * 60;
      _isActiveTestRunning = true;
      _startNewQuestion(); // Start timer for first question
      notifyListeners();

      print(
        '🟢 GRAND TEST: started attempt=$_activeAttemptId questions=${_activeTestQuestions.length}',
      );
      return true;
    } else {
      lastError = ApiService.errorMessage(
        response['error'],
        'Failed to start grand test',
      );
      print('Failed to generate test: ${response['error']}');
      return false;
    }
  }

  Future<bool> startMiniTest() async {
    print('🟢 MINI TEST: startMiniTest() called');
    final response = await ApiService.startMiniTest();
    print('🟢 MINI TEST: API response success=${response['success']}');

    if (response['success'] == true && response['data'] is Map) {
      final data = response['data'] as Map;
      _activeExamId = data['exam_id'];
      _activeAttemptId = data['attempt_id'];
      _isPyqSession = false;
      final questionsList = data['questions'] as List? ?? [];

      if (questionsList.isEmpty) {
        lastError = 'No questions generated for mini test';
        return false;
      }

      // Mini Mock MUST have exactly 20 questions
      if (questionsList.length != 20) {
        lastError =
            'Mini Mock requires exactly 20 questions. Received: ${questionsList.length}';
        print('🔴 MINI TEST: Invalid question count: ${questionsList.length}');
        return false;
      }

      _activeTestQuestions = questionsList.map((q) {
        final optionsMap = q['options'] as Map<String, dynamic>? ?? {};
        // Determine correct option index from correct_answer
        int correctIndex = 0;
        final correctAnswer = q['correct_answer'] as String?;
        if (correctAnswer != null && correctAnswer.isNotEmpty) {
          correctIndex = correctAnswer.codeUnitAt(0) - 65; // A=0, B=1, C=2, D=3
          if (correctIndex < 0 || correctIndex > 3) correctIndex = 0;
        }

        return Question(
          id: q['id'].toString(),
          category: q['exam_name'] ?? 'Mini Mock Test',
          subject: q['subject'] ?? 'Mixed',
          chapter: q['chapter'] ?? '',
          topic: q['topic'] ?? '',
          vignette: q['question'] ?? '',
          questionImage: q['question_image'],
          options: [
            OptionModel(text: optionsMap['A'] ?? ''),
            OptionModel(text: optionsMap['B'] ?? ''),
            OptionModel(text: optionsMap['C'] ?? ''),
            OptionModel(text: optionsMap['D'] ?? ''),
          ],
          correctOptionIndex: correctIndex,
          explanation: q['explanation'] ?? '',
          explanationImage: q['answer_image']?.toString(),
          highYieldFacts: [],
          isGuessed: false,
          isMarkedForReview: false,
          year: q['year'],
          session: q['session'],
          tablesFlowcharts: q['tables_flowcharts'],
          isImportant: q['is_important'] ?? false,
        );
      }).toList();

      _activeTestCurrentIndex = 0;
      _activeTestAnswers.clear();
      _activeTestGuesses.clear();
      _activeTestReviewed.clear();
      _questionStartTimes.clear();
      _questionAnsweringTimes.clear();
      _questionReviewingTimes.clear();
      // Duration comes from the backend response
      final duration = data['duration'] as int? ?? 25;
      _timerSecondsRemaining.value = duration * 60;
      _isActiveTestRunning = true;
      _startNewQuestion(); // Start timer for first question
      notifyListeners();

      print(
        '🟢 MINI TEST: started attempt=$_activeAttemptId questions=${_activeTestQuestions.length} currentIndex=$_activeTestCurrentIndex',
      );
      return true;
    } else {
      print('🔴 MINI TEST: Failed to generate mini test: ${response['error']}');
      return false;
    }
  }

  Future<Map<String, dynamic>> startPyqTest({
    required int examId,
    required int topicId,
  }) async {
    lastError = null;
    final response = await ApiService.startPyqTest(
      examId: examId,
      topicId: topicId,
    );
    if (response['success'] != true || response['data'] is! Map) {
      lastError = ApiService.errorMessage(
        response['error'],
        'Could not start PYQ test',
      );
      return {'success': false, 'error': lastError};
    }
    final data = response['data'] as Map;
    _activeExamId = data['exam_id'];
    _activeAttemptId = data['attempt_id'];
    _isPyqSession = true;
    final questionsList = data['questions'] as List? ?? [];
    if (questionsList.isEmpty) {
      lastError = 'No PYQ questions for this topic';
      return {'success': false, 'error': lastError};
    }
    _activeTestQuestions = questionsList.map((q) {
      final map = q is Map ? Map<String, dynamic>.from(q) : <String, dynamic>{};
      final optionsMap = map['options'] is Map
          ? Map<String, dynamic>.from(map['options'] as Map)
          : <String, dynamic>{};
      int correctIndex = 0;
      final correctAnswer = (map['correct_answer'] ?? map['correct_option'])
          ?.toString();
      if (correctAnswer != null && correctAnswer.isNotEmpty) {
        correctIndex = correctAnswer.codeUnitAt(0) - 65;
        if (correctIndex < 0 || correctIndex > 3) correctIndex = 0;
      }
      return Question(
        id: '${map['id'] ?? ''}',
        category: map['exam_name']?.toString() ?? 'PYQ',
        subject: map['subject']?.toString() ?? 'PYQ',
        chapter: map['chapter']?.toString() ?? '',
        topic: map['topic']?.toString() ?? '',
        vignette: (map['question'] ?? map['question_text'] ?? '').toString(),
        questionImage: map['question_image'],
        options: [
          OptionModel(text: optionsMap['A']?.toString() ?? ''),
          OptionModel(text: optionsMap['B']?.toString() ?? ''),
          OptionModel(text: optionsMap['C']?.toString() ?? ''),
          OptionModel(text: optionsMap['D']?.toString() ?? ''),
        ],
        correctOptionIndex: correctIndex,
        explanation: map['explanation']?.toString() ?? '',
        highYieldFacts: [],
        isGuessed: false,
        isMarkedForReview: false,
        year: map['year'],
        session: map['session'],
        tablesFlowcharts: map['tables_flowcharts'],
        isImportant: map['is_important'] == true,
      );
    }).toList();
    _activeTestCurrentIndex = 0;
    _activeTestAnswers.clear();
    _activeTestGuesses.clear();
    _activeTestReviewed.clear();
    _questionStartTimes.clear();
    _questionAnsweringTimes.clear();
    _questionReviewingTimes.clear();
    final duration = data['duration'] as int? ?? 25;
    _timerSecondsRemaining.value = duration * 60;
    _isActiveTestRunning = true;
    _startNewQuestion();
    notifyListeners();
    return {'success': true};
  }

  Future<void> selectTestOption(int optionIndex) async {
    debugPrint('========== ANSWER SELECTED ==========');
    debugPrint('isActiveTestRunning: $_isActiveTestRunning');
    debugPrint('activeAttemptId: $_activeAttemptId');
    debugPrint('activeTestQuestions.length: ${_activeTestQuestions.length}');
    debugPrint('currentIndex: $_activeTestCurrentIndex');
    debugPrint('optionIndex: $optionIndex');

    if (_isActiveTestRunning) {
      final now = DateTime.now();
      final currentIndex = _activeTestCurrentIndex;

      // Calculate answering time for this question
      if (_questionStartTimes.containsKey(currentIndex)) {
        final elapsed = now
            .difference(_questionStartTimes[currentIndex]!)
            .inSeconds;
        _questionAnsweringTimes[currentIndex] = elapsed;
      }

      _activeTestAnswers[currentIndex] = optionIndex;
      notifyListeners();

      if (_activeAttemptId != null && _activeTestQuestions.isNotEmpty) {
        final q = _activeTestQuestions[currentIndex];
        final optionChar = String.fromCharCode(65 + optionIndex);

        debugPrint('attemptId: $_activeAttemptId');
        debugPrint('questionId: ${q.id}');
        debugPrint('selectedAnswer: $optionChar');
        debugPrint('isGuess: ${q.isGuessed}');
        debugPrint('======================================');

        // Calculate reviewing time if user had previously answered this question
        int reviewingTime = 0;
        if (_questionReviewingTimes.containsKey(currentIndex)) {
          reviewingTime = _questionReviewingTimes[currentIndex]!;
        }

        if (_isPyqSession) {
          await ApiService.savePyqAnswer({
            'attempt_id': _activeAttemptId,
            'question_id': int.tryParse(q.id) ?? 0,
            'selected_answer': optionChar,
          });
        } else {
          final requestData = {
            'attempt_id': _activeAttemptId,
            'question_id': int.tryParse(q.id) ?? 0,
            'selected_answer': optionChar,
            'answering_time': _questionAnsweringTimes[currentIndex] ?? 0,
            'reviewing_time': reviewingTime,
            'is_guess': q.isGuessed,
            'is_doubt': false,
            'is_bookmarked': q.isBookmarked,
          };

          debugPrint('>>> ABOUT TO CALL saveAnswer <<<');
          debugPrint('REQUEST DATA: $requestData');

          try {
            final result = await ApiService.saveAnswer(requestData);

            debugPrint('========== SAVE ANSWER RESULT ==========');
            debugPrint('result: $result');
            debugPrint('success: ${result['success']}');
            debugPrint('error: ${result['error']}');
            debugPrint('status_code: ${result['status_code']}');
            debugPrint('========================================');

            if (result['success'] != true) {
              debugPrint('!!!!!!!! SAVE ANSWER FAILED !!!!!!!!');
              debugPrint('QUESTION: ${q.id}');
              debugPrint('ANSWER: $optionChar');
              debugPrint('ERROR: ${result['error']}');
              debugPrint('STATUS: ${result['status_code']}');
            } else {
              debugPrint('✅ ANSWER SAVED SUCCESSFULLY TO BACKEND');
            }
          } catch (e, stackTrace) {
            debugPrint('!!!!!!!! SAVE ANSWER EXCEPTION !!!!!!!!');
            debugPrint('ERROR: $e');
            debugPrint('STACK: $stackTrace');
          }

          debugPrint('>>> saveAnswer CALL FINISHED <<<');
        }
      }
    }
    debugPrint('========== SELECT OPTION END ==========');
  }

  void nextTestQuestion() {
    if (_activeTestCurrentIndex < _activeTestQuestions.length - 1) {
      _finishCurrentQuestion();
      _activeTestCurrentIndex++;
      _startNewQuestion();
      notifyListeners();
      print(
        '🟢 NEXT: currentIndex=$_activeTestCurrentIndex, length=${_activeTestQuestions.length}',
      );
    } else {
      print(
        '🟡 NEXT: already at last question (index=$_activeTestCurrentIndex, length=${_activeTestQuestions.length})',
      );
    }
  }

  void previousTestQuestion() {
    if (_activeTestCurrentIndex > 0) {
      _finishCurrentQuestion();
      _activeTestCurrentIndex--;
      _startNewQuestion();
      notifyListeners();
      print(
        '🟢 PREV: currentIndex=$_activeTestCurrentIndex, length=${_activeTestQuestions.length}',
      );
    } else {
      print(
        '🟡 PREV: already at first question (index=$_activeTestCurrentIndex)',
      );
    }
  }

  void jumpToQuestion(int index) {
    if (index >= 0 && index < _activeTestQuestions.length) {
      _finishCurrentQuestion();
      _activeTestCurrentIndex = index;
      _startNewQuestion();
      notifyListeners();
      print(
        '🟢 JUMP: currentIndex=$_activeTestCurrentIndex, length=${_activeTestQuestions.length}',
      );
    } else {
      print(
        '🔴 JUMP: invalid index=$index, length=${_activeTestQuestions.length}',
      );
    }
  }

  void _startNewQuestion() {
    // Record when this question was first shown
    _questionStartTimes[_activeTestCurrentIndex] = DateTime.now();
  }

  void _finishCurrentQuestion() {
    // Calculate time spent on the current question
    if (_questionStartTimes.containsKey(_activeTestCurrentIndex)) {
      final elapsed = DateTime.now()
          .difference(_questionStartTimes[_activeTestCurrentIndex]!)
          .inSeconds;
      _questionAnsweringTimes[_activeTestCurrentIndex] = elapsed;
      // Clear start time since we're leaving this question
      _questionStartTimes.remove(_activeTestCurrentIndex);
    }
  }

  Future<void> submitTest({int? timeTakenSeconds}) async {
    // Finalize time for current question before submitting
    _finishCurrentQuestion();

    // Calculate total elapsed time from test start
    final totalElapsed =
        _questionAnsweringTimes.values.fold<int>(0, (a, b) => a + b) +
        _questionReviewingTimes.values.fold<int>(0, (a, b) => a + b);

    _isActiveTestRunning = false;
    incrementDailyActivity();

    if (_isPyqSession && _activeAttemptId != null) {
      final response = await ApiService.submitPyqTest(_activeAttemptId!);
      if (response['success'] == true && response['data'] is Map) {
        final result = response['data'] as Map;
        _testHistory.add({
          'date': DateTime.now(),
          'marks': result['score'] ?? result['marks'] ?? 0,
          'maxMarks':
              (result['total_questions'] ?? _activeTestQuestions.length) * 4,
          'accuracy': result['percentage'] ?? result['accuracy'] ?? 0.0,
          'correct': result['correct'] ?? result['correct_answers'] ?? 0,
          'wrong': result['wrong'] ?? result['wrong_answers'] ?? 0,
          'guesses': 0,
          'bookmarks': 0,
          'timeTaken':
              timeTakenSeconds ??
              (selectedTimeMinutes * 60 - _timerSecondsRemaining.value),
          'questionCount':
              result['total_questions'] ?? _activeTestQuestions.length,
        });
        notifyListeners();
        await fetchPerformance(); // Refresh overall performance after test submission
        await fetchPerformanceHistory(); // Refresh performance data after test submission
        await fetchHeatmap(); // Refresh heatmap after test submission
        await fetchStreak(); // Refresh streak after test submission
        return;
      }
    } else if (_activeExamId != null) {
      final response = await ApiService.submitTest({
        'exam_id': _activeExamId,
        'time_taken': totalElapsed,
        'attempt_id': _activeAttemptId,
      });

      if (response['success'] == true && response['data'] is Map) {
        final raw = response['data'] as Map;
        final result = raw['result'] is Map ? raw['result'] as Map : raw;
        _testHistory.add({
          'date': DateTime.now(),
          'marks': result['marks'] ?? result['score'] ?? 0,
          'maxMarks':
              (result['total_questions'] ?? _activeTestQuestions.length) * 4,
          'accuracy': result['accuracy'] ?? result['guess_accuracy'] ?? 0.0,
          'correct':
              result['correct_answers'] ?? result['correct_questions'] ?? 0,
          'wrong': result['wrong_answers'] ?? result['wrong_questions'] ?? 0,
          'guesses': result['guesses'] ?? result['guess_answers'] ?? 0,
          'bookmarks':
              result['bookmarks'] ?? result['bookmarked_questions'] ?? 0,
          'timeTaken':
              timeTakenSeconds ??
              (selectedTimeMinutes * 60 - _timerSecondsRemaining.value),
          'questionCount':
              result['total_questions'] ?? _activeTestQuestions.length,
        });
        notifyListeners();
        await fetchPerformance(); // Refresh overall performance after test submission
        await fetchPerformanceHistory(); // Refresh performance history after test submission
        await fetchHeatmap(); // Refresh heatmap after test submission
        await fetchStreak(); // Refresh streak after test submission
        return;
      }
    }

    // Fallback if no backend
    int correctCount = 0;
    int wrongCount = 0;
    int guessCount = _activeTestQuestions.where((q) {
      final index = _activeTestQuestions.indexOf(q);
      return q.isGuessed && _activeTestAnswers.containsKey(index);
    }).length;
    int bookmarkCount = 0;

    for (int i = 0; i < _activeTestQuestions.length; i++) {
      final userAns = _activeTestAnswers[i] ?? -1;
      final q = _activeTestQuestions[i];
      if (_activeTestAnswers.containsKey(i)) {
        if (userAns == q.correctOptionIndex) {
          correctCount++;
        } else {
          wrongCount++;
        }
      }
      if (q.isBookmarked) {
        bookmarkCount++;
      }
    }

    final marks = (correctCount * 4) - (wrongCount * 1);
    final maxMarks = _activeTestQuestions.length * 4;
    final pct = _activeTestQuestions.isNotEmpty
        ? ((correctCount / _activeTestQuestions.length) * 100)
        : 0.0;

    _testHistory.add({
      'date': DateTime.now(),
      'marks': marks,
      'maxMarks': maxMarks,
      'accuracy': pct,
      'correct': correctCount,
      'wrong': wrongCount,
      'guesses': guessCount,
      'bookmarks': bookmarkCount,
      'timeTaken':
          timeTakenSeconds ??
          (selectedTimeMinutes * 60 - _timerSecondsRemaining.value),
      'questionCount': _activeTestQuestions.length,
    });

    notifyListeners();
    await fetchStreak(); // Refresh streak after test submission (fallback)
  }

  // Fetch test result from backend
  Future<Map<String, dynamic>?> fetchTestResult(int attemptId) async {
    try {
      print(
        '🟢 GRAND TEST RESULT API: Fetching result for attempt_id=$attemptId',
      );
      final response = await ApiService.getResult(attemptId);
      print(
        '🟢 GRAND TEST RESULT API: status=${response['success']}, keys=${response.keys}',
      );
      if (response['success']) {
        final data = response['data'] as Map<String, dynamic>;
        print('🟢 GRAND TEST RESULT API: response keys=${data.keys}');
        print(
          '🟢 GRAND TEST RESULT API: total_questions=${data['total_questions']}, correct_answers=${data['correct_answers']}, wrong_answers=${data['wrong_answers']}, skipped_questions=${data['skipped_questions']}, score=${data['score']}, percentage=${data['percentage']}, marks=${data['marks']}, accuracy=${data['accuracy']}',
        );
        print(
          '🟢 GRAND TEST RESULT API: bookmarked_questions=${data['bookmarked_questions']}, guess_answers=${data['guess_answers']}, correct_guesses=${data['correct_guesses']}, wrong_guesses=${data['wrong_guesses']}, guess_accuracy=${data['guess_accuracy']}',
        );
        print(
          '🟢 GRAND TEST RESULT API: time_analytics=${data['time_analytics']}',
        );
        if (data['questions'] != null) {
          print(
            '🟢 GRAND TEST RESULT API: questions count=${(data['questions'] as List).length}',
          );
          if ((data['questions'] as List).isNotEmpty) {
            final firstQ = (data['questions'] as List).first;
            print(
              '🟢 GRAND TEST RESULT API: first question keys=${firstQ.keys}',
            );
            print(
              '🟢 GRAND TEST RESULT API: first question explanation="${firstQ['explanation']}"',
            );
            print(
              '🟢 GRAND TEST RESULT API: first question explanation_blocks=${firstQ['explanation_blocks']}',
            );
          }
        }

        // Update activeTestQuestions with correct data from backend result
        final backendQuestions = data['questions'] as List<dynamic>;
        if (backendQuestions.isNotEmpty) {
          // Create a map for quick lookup by question_id
          final backendQuestionMap = <String, Map<String, dynamic>>{};
          for (final q in backendQuestions) {
            backendQuestionMap[q['question_id'].toString()] = q;
          }

          // Update local questions with correct answers and explanations
          _activeTestQuestions = _activeTestQuestions.map((localQuestion) {
            final backendQ = backendQuestionMap[localQuestion.id];
            if (backendQ == null) return localQuestion;

            final correctAnswer = backendQ['correct_answer'] as String?;
            int correctIndex = 0;
            if (correctAnswer != null && correctAnswer.isNotEmpty) {
              correctIndex = correctAnswer.codeUnitAt(0) - 65;
              if (correctIndex < 0 || correctIndex > 3) correctIndex = 0;
            }

            return localQuestion.copyWith(
              correctOptionIndex: correctIndex,
              explanation: backendQ['explanation'] ?? '',
              explanationImage: backendQ['answer_image'],
              explanationBlocks:
                  (backendQ['explanation_blocks'] as List<dynamic>?)
                      ?.whereType<Map>()
                      .map((block) => Map<String, dynamic>.from(block))
                      .toList() ??
                  [],
              // Note: We don't update options as they should already match
            );
          }).toList();
        }

        return data;
      }
      print('🔴 GRAND TEST RESULT API: Failed - ${response['error']}');
      return null;
    } catch (e) {
      print('🔴 GRAND TEST RESULT API: Exception - $e');
      return null;
    }
  }

  // Fetch user's bookmarked questions for Home screen
  Future<void> fetchHomeBookmarks() async {
    if (_isLoadingHomeBookmarks) return;
    _isLoadingHomeBookmarks = true;

    try {
      final response = await ApiService.getUserBookmarks();
      if (response['success']) {
        final data = response['data'] as Map<String, dynamic>;
        // Backend returns { "count": X, "bookmarks": [...] }
        final bookmarks = data['bookmarks'] as List<dynamic>? ?? [];
        _homeBookmarks = bookmarks
            .whereType<Map>()
            .map((q) => Map<String, dynamic>.from(q))
            .toList();
        print('🟢 HOME BOOKMARKS: loaded=${_homeBookmarks.length}');
      }
    } catch (e) {
      print('Error fetching home bookmarks: $e');
    } finally {
      _isLoadingHomeBookmarks = false;
      notifyListeners();
    }
  }

  Future<void> fetchQuestionOfTheDayBookmarks() async {
    if (_isLoadingQodBookmarks) return;
    _isLoadingQodBookmarks = true;

    try {
      final response = await ApiService.getDailyQuestionBookmarks();
      if (response['success']) {
        final data = response['data'] as Map<String, dynamic>;
        // Backend returns { "count": X, "bookmarks": [...] }
        final bookmarks = data['bookmarks'] as List<dynamic>? ?? [];
        _qodBookmarks = bookmarks
            .whereType<Map>()
            .map((q) => Map<String, dynamic>.from(q))
            .toList();
        print('🟢 QOD BOOKMARKS: loaded=${_qodBookmarks.length}');
      }
    } catch (e) {
      print('Error fetching QOD bookmarks: $e');
    } finally {
      _isLoadingQodBookmarks = false;
      notifyListeners();
    }
  }

  Future<void> fetchQuestionOfTheDay() async {
    // Check if we have valid cached data (24-hour TTL)
    if (_isQuestionOfTheDayCacheValid() && _questionOfTheDay != null) {
      print(
        '🟢 QUESTION OF THE DAY: Using cached data (fetched at $_questionOfTheDayFetchedAt)',
      );
      return;
    }

    if (_isLoadingQuestionOfTheDay) return;
    _isLoadingQuestionOfTheDay = true;

    try {
      resetQuestionOfTheDayAnswer();
      final response = await ApiService.getQuestionOfTheDay();
      print('🟢 QUESTION OF THE DAY API: response=$response');
      // Backend now returns data directly (not wrapped in success/data)
      if (response['success'] == true) {
        // ApiService wraps successful responses in {success: true, data: ...}
        final data = response['data'] as Map<String, dynamic>;
        thoughtOfTheDay = data['thought_of_the_day']?.toString();
        if (data['question'] != null) {
          _questionOfTheDay = Map<String, dynamic>.from(data['question']);
        } else {
          _questionOfTheDay = null;
        }
        print('🟢 QUESTION OF THE DAY: loaded=${_questionOfTheDay != null}');
      } else if (response['thought_of_the_day'] != null ||
          response['question'] != null) {
        // Direct backend response (no ApiService wrapper)
        final data = response as Map<String, dynamic>;
        thoughtOfTheDay = data['thought_of_the_day']?.toString();
        if (data['question'] != null) {
          _questionOfTheDay = Map<String, dynamic>.from(data['question']);
        } else {
          _questionOfTheDay = null;
        }
        print(
          '🟢 QUESTION OF THE DAY: loaded=${_questionOfTheDay != null} (direct)',
        );
      } else {
        print('🔴 QUESTION OF THE DAY: Failed - ${response['error']}');
        _questionOfTheDay = null;
      }

      // Update cache timestamp on successful fetch
      if (_questionOfTheDay != null) {
        _questionOfTheDayFetchedAt = DateTime.now();
        await _persistQodCache();
      }
    } catch (e) {
      print('Error fetching question of the day: $e');
      _questionOfTheDay = null;
    } finally {
      _isLoadingQuestionOfTheDay = false;
      notifyListeners();
    }
  }

  Future<void> _persistQodCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_questionOfTheDay != null && _questionOfTheDayFetchedAt != null) {
        await prefs.setString('qod_data', jsonEncode(_questionOfTheDay));
        await prefs.setString(
          'qod_fetched_at',
          _questionOfTheDayFetchedAt!.toIso8601String(),
        );
        // Also persist the question ID for answer state association
        final questionId =
            _questionOfTheDay!['id']?.toString() ??
            _questionOfTheDay!['question_id']?.toString() ??
            '';
        if (questionId.isNotEmpty) {
          await prefs.setString('qod_question_id', questionId);
        }
      }
    } catch (e) {
      print('Error persisting QOD cache: $e');
    }
  }

  Future<void> _restoreQodCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataStr = prefs.getString('qod_data');
      final fetchedAtStr = prefs.getString('qod_fetched_at');
      final questionId = prefs.getString('qod_question_id');

      if (dataStr != null && fetchedAtStr != null) {
        final fetchedAt = DateTime.parse(fetchedAtStr);
        final now = DateTime.now();

        // Check if cache is still valid (24 hours)
        if (now.difference(fetchedAt) < _qodCacheTtl) {
          _questionOfTheDay = jsonDecode(dataStr) as Map<String, dynamic>;
          _questionOfTheDayFetchedAt = fetchedAt;
          _questionOfTheDayAnsweredQuestionId = questionId;
          print(
            '🟢 QUESTION OF THE DAY: Restored from cache (fetched at $fetchedAt)',
          );
        } else {
          print('🟢 QUESTION OF THE DAY: Cache expired, will fetch fresh');
          await _clearQodCache();
        }
      }
    } catch (e) {
      print('Error restoring QOD cache: $e');
      await _clearQodCache();
    }
  }

  Future<void> _clearQodCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('qod_data');
      await prefs.remove('qod_fetched_at');
      await prefs.remove('qod_question_id');
    } catch (e) {
      print('Error clearing QOD cache: $e');
    }
  }

  // Fetch all home screen data
  Future<void> fetchHomeData() async {
    if (_isLoadingHomeData) return;
    _isLoadingHomeData = true;

    try {
      final futures = <Future<void>>[
        fetchHomeBookmarks(),
        fetchQuestionOfTheDay(),
        fetchTodos(),
        fetchHeatmap(),
      ];
      // Only fetch authenticated QOD bookmarks for logged-in users.
      if (_isLoggedIn) {
        futures.add(fetchQuestionOfTheDayBookmarks());
      }
      await Future.wait(futures);
    } finally {
      _isLoadingHomeData = false;
      notifyListeners();
    }
  }

  // Fetch overall performance from backend
  Future<void> fetchPerformance() async {
    try {
      print('🟢 PERFORMANCE: Fetching performance overview...');
      final response = await ApiService.getPerformanceOverview();
      print('🟢 PERFORMANCE: Response success=${response['success']}');
      if (response['success'] && response['data'] is Map) {
        final data = response['data'] as Map<String, dynamic>;
        print('🟢 PERFORMANCE: Overall data=$data');
        // The overall data is in data['overall']
        if (data['overall'] != null) {
          _performanceOverall = Map<String, dynamic>.from(data['overall']);
        }
        // Store national rank and other profile info
        if (data['national_rank'] != null) {
          _performanceNationalRank = data['national_rank'];
        }
        notifyListeners();
      }
    } catch (e) {
      print('🔴 PERFORMANCE: Error fetching performance - $e');
    }
  }

  // Fetch test history from backend
  Future<void> fetchPerformanceHistory() async {
    try {
      print('🟢 PERFORMANCE HISTORY: Fetching previous test history...');
      final response = await ApiService.getPreviousHistory();
      print('🟢 PERFORMANCE HISTORY: Response success=${response['success']}');
      if (response['success'] && response['data'] is Map) {
        final data = response['data'] as Map<String, dynamic>;
        // Backend now returns { "tests": [...], "total_tests": N }
        final tests = data['tests'] as List<dynamic>? ?? [];
        print('🟢 PERFORMANCE HISTORY: Found ${tests.length} tests');

        // Clear and repopulate test history from backend
        _testHistory.clear();

        for (final test in tests) {
          final testMap = Map<String, dynamic>.from(test);
          // Parse date
          DateTime? date;
          if (testMap['date'] != null) {
            try {
              date = DateTime.parse(testMap['date'].toString());
            } catch (e) {
              date = DateTime.now();
            }
          } else {
            date = DateTime.now();
          }

          _testHistory.add({
            'date': date,
            'marks': testMap['score'] ?? 0,
            'maxMarks': testMap['max_marks'] ?? 0,
            'accuracy':
                (testMap['accuracy_percentage'] ?? testMap['percentage'] ?? 0)
                    .toDouble(),
            'correct': testMap['correct'] ?? 0,
            'wrong': testMap['wrong'] ?? 0,
            'skipped': testMap['skipped'] ?? 0,
            'totalQuestions': testMap['total_questions'] ?? 0,
            'attempted': testMap['attempted'] ?? 0,
            'percentage': (testMap['percentage'] ?? 0).toDouble(),
            'guesses': testMap['total_guesses'] ?? 0,
            'correctGuesses': testMap['correct_guesses'] ?? 0,
            'wrongGuesses': testMap['wrong_guesses'] ?? 0,
            'guessAccuracy': (testMap['guess_accuracy'] ?? 0).toDouble(),
            'timeTaken': testMap['time_taken'] ?? 0,
            'attemptId': testMap['attempt_id'],
            'examId': testMap['exam_id'],
            'examName': testMap['exam_name'],
            'examType': testMap['exam_type'],
          });
        }

        notifyListeners();
      }
    } catch (e) {
      print('🔴 PERFORMANCE HISTORY: Error - $e');
    }
  }

  // Store for performance overview
  Map<String, dynamic> _performanceOverall = {};
  Map<String, dynamic> get performanceOverall => _performanceOverall;

  int _performanceNationalRank = 0;
  int get performanceNationalRank => _performanceNationalRank;

  void quitTest() {
    _finishCurrentQuestion();
    _isActiveTestRunning = false;
    _activeTestQuestions.clear();
    _activeTestGuesses.clear();
    _activeTestReviewed.clear();
    _questionStartTimes.clear();
    _questionAnsweringTimes.clear();
    _questionReviewingTimes.clear();
    notifyListeners();
  }

  void tickTimer() {
    if (!_isActiveTestRunning) return;

    if (_timerSecondsRemaining.value > 0) {
      _timerSecondsRemaining.value--;

      // Debug logging for timer
      final elapsedSeconds =
          (_activeTestQuestions.isNotEmpty ? selectedTimeMinutes * 60 : 0) -
          _timerSecondsRemaining.value;
      print(
        '🟢 TEST TIMER: elapsed=$elapsedSeconds remaining=${_timerSecondsRemaining.value}',
      );
    } else if (_timerSecondsRemaining.value == 0) {
      // Time's up - auto submit
      submitTest();
    }
  }

  // Constructor: Initialize heatmap
  AppState();

  void toggleReview(String questionId) {
    final index = _questions.indexWhere((q) => q.id == questionId);

    if (index != -1) {
      _questions[index] = _questions[index].copyWith(
        isMarkedForReview: !_questions[index].isMarkedForReview,
      );
    }

    final activeIndex = _activeTestQuestions.indexWhere(
      (q) => q.id == questionId,
    );
    if (activeIndex != -1) {
      _activeTestQuestions[activeIndex] = _activeTestQuestions[activeIndex]
          .copyWith(
            isMarkedForReview:
                !_activeTestQuestions[activeIndex].isMarkedForReview,
          );
    }
    notifyListeners();
  }
}

// Private class to hold pending registration data during Firebase verification
class _PendingRegistrationData {
  final String name;
  final String email;
  final String phone;
  final String formattedMobile;
  final String password;
  final int stateId;
  final int universityId;
  final int medicalCollegeId;
  final int yearId;

  _PendingRegistrationData({
    required this.name,
    required this.email,
    required this.phone,
    required this.formattedMobile,
    required this.password,
    required this.stateId,
    required this.universityId,
    required this.medicalCollegeId,
    required this.yearId,
  });
}

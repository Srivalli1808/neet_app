import 'dart:async';
import 'dart:convert';
import 'dart:io'
    show Platform, SocketException, HttpException, HandshakeException;
import 'dart:typed_data' show Uint8List;
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'device_management_service.dart';

class ApiService {
  static const String _hostOverride = String.fromEnvironment(
    'API_HOST',
    defaultValue: '',
  );

  static String _customHost = '';

  /// Laptop loopback from the Android emulator is 10.0.2.2, not localhost.
  static String get host {
    if (_customHost.isNotEmpty) {
      return _customHost.replaceAll(RegExp(r'/$'), '');
    }

    const configuredHost = String.fromEnvironment('API_BASE_URL');
    if (configuredHost.isNotEmpty) {
      return configuredHost.replaceAll(RegExp(r'/$'), '');
    }

    if (_hostOverride.isNotEmpty) {
      final raw = _hostOverride.trim();
      if (raw.startsWith('http://') || raw.startsWith('https://')) {
        return raw.replaceAll(RegExp(r'/$'), '');
      }
      return 'http://$raw';
    }

    if (kIsWeb) return 'https://sinuscore.onrender.com';
    if (Platform.isAndroid) return 'http://10.0.2.2:8000';
    return 'http://127.0.0.1:8000';
  }

  static String get apiBase => '$host/api';
  static String get pyqBase => '$host/pyq';

  /// Back-compat alias used by older call sites.
  static String get effectiveBaseUrl => apiBase;
  static set customBaseUrl(String url) => _customHost = url;

  // Shared HTTP client with connection pooling
  static final http.Client _httpClient = http.Client();

  /// Configurable timeouts per operation type
  /// Increased to accommodate Render free tier cold starts (30-60+ seconds)
  static const Duration _defaultTimeout = Duration(seconds: 60);
  static const Duration _longTimeout = Duration(seconds: 120);
  static const Duration _uploadTimeout = Duration(seconds: 120);
  static const Duration _authTimeout = Duration(seconds: 60);

  // Cache for SharedPreferences instance
  static SharedPreferences? _prefsCache;
  static Future<SharedPreferences> get _prefs async {
    _prefsCache ??= await SharedPreferences.getInstance();
    return _prefsCache!;
  }

  // Token cache to avoid repeated SharedPreferences reads
  static String? _cachedAuthToken;
  static void _clearTokenCache() {
    _cachedAuthToken = null;
  }

  // Request deduplication: track in-flight requests
  static final Map<String, Future<Map<String, dynamic>>> _inFlightRequests = {};

  static String errorMessage(
    dynamic error, [
    String fallback = 'Request failed',
  ]) {
    if (error == null) return fallback;
    if (error is String && error.isNotEmpty) return error;
    if (error is Map) {
      final msg =
          error['message'] ??
          error['error'] ??
          error['detail'] ??
          error['non_field_errors'];
      if (msg is List && msg.isNotEmpty) return msg.first.toString();
      if (msg != null) return msg.toString();
    }
    return error.toString();
  }

  static Future<Map<String, String>> _getHeaders({bool withAuth = true}) async {
    String? token;
    if (withAuth) {
      if (_cachedAuthToken != null) {
        token = _cachedAuthToken;
      } else {
        final prefs = await _prefs;
        token = prefs.getString('auth_token');
        if (token != null && token.isNotEmpty) {
          _cachedAuthToken = token;
        }
      }
    }
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (withAuth && token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
    debugPrint(
      'Ã°Å¸Å¸Â¢ _getHeaders: withAuth=$withAuth, hasToken=${token != null && token.isNotEmpty}, tokenPrefix=${token != null ? token.substring(0, token.length > 10 ? 10 : token.length) : "null"}',
    );
    return headers;
  }

  static dynamic _safeDecode(http.Response response) {
    try {
      if (response.body.isEmpty) return <String, dynamic>{};
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'detail': response.body.length > 500
            ? response.body.substring(0, 500)
            : response.body,
        'status_code': response.statusCode,
        'raw_error': e.toString(),
      };
    }
  }

  static List<dynamic> _extractList(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is Map<String, dynamic>) {
      for (final key in [
        'results',
        'data',
        'exams',
        'subjects',
        'chapters',
        'topics',
        'questions',
        'bookmarks',
        'plans',
      ]) {
        final value = decoded[key];
        if (value is List) return value;
      }
      if (decoded['data'] is Map && decoded['data']['results'] is List) {
        return decoded['data']['results'] as List;
      }
    }
    return [];
  }

  static Map<String, dynamic>? _unwrapData(dynamic data) {
    if (data is! Map) return null;
    if (data['success'] == false) return null;
    if (data['data'] is Map)
      return Map<String, dynamic>.from(data['data'] as Map);
    return Map<String, dynamic>.from(data);
  }

  static bool _ok(int status) => status >= 200 && status < 300;

  /// Classify exceptions for better error handling
  static _ApiError _classifyError(dynamic error, String url) {
    if (error is TimeoutException) {
      return _ApiError(
        type: _ApiErrorType.timeout,
        message: 'Request timed out. Please check your connection.',
        originalError: error,
      );
    }
    if (error is SocketException || error is HandshakeException) {
      return _ApiError(
        type: _ApiErrorType.network,
        message: 'Network error. Please check your internet connection.',
        originalError: error,
      );
    }
    if (error is FormatException) {
      return _ApiError(
        type: _ApiErrorType.malformedResponse,
        message: 'Invalid response from server.',
        originalError: error,
      );
    }
    if (error is HttpException) {
      return _ApiError(
        type: _ApiErrorType.httpError,
        message: 'Server error. Please try again.',
        originalError: error,
      );
    }
    return _ApiError(
      type: _ApiErrorType.unknown,
      message: error.toString(),
      originalError: error,
    );
  }

  static Future<bool> refreshAccessToken() async {
    try {
      final prefs = await _prefs;
      final refresh = prefs.getString('refresh_token');
      if (refresh == null || refresh.isEmpty) return false;

      final response = await _httpClient
          .post(
            Uri.parse('$apiBase/token/refresh/'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'refresh': refresh}),
          )
          .timeout(_authTimeout);

      final data = _safeDecode(response);
      if (_ok(response.statusCode) && data is Map && data['access'] != null) {
        await prefs.setString('auth_token', data['access'].toString());
        _cachedAuthToken = data['access'].toString();
        return true;
      }
    } catch (e) {
      debugPrint('Token refresh failed: $e');
    }
    return false;
  }

  // Core HTTP methods with timeout and deduplication
  static Future<Map<String, dynamic>> _request({
    required String method,
    required String url,
    Map<String, String>? headers,
    Object? body,
    bool auth = true,
    bool deduplicate = true,
    Duration? timeout,
    bool isIdempotent = true,
  }) async {
    final cacheKey = '$method:$url:${body?.toString() ?? ''}';

    if (deduplicate && isIdempotent) {
      final existing = _inFlightRequests[cacheKey];
      if (existing != null) {
        debugPrint('Ã°Å¸Å¸Â¡ Deduplicating request: $cacheKey');
        return existing;
      }
    }

    final future = _executeRequest(
      method: method,
      url: url,
      headers: headers,
      body: body,
      auth: auth,
      timeout: timeout,
    );

    if (deduplicate && isIdempotent) {
      _inFlightRequests[cacheKey] = future;
      future.whenComplete(() => _inFlightRequests.remove(cacheKey));
    }

    return future;
  }

  static Future<Map<String, dynamic>> _executeRequest({
    required String method,
    required String url,
    Map<String, String>? headers,
    Object? body,
    bool auth = true,
    bool retry = true,
    Duration? timeout,
  }) async {
    final effectiveTimeout = timeout ?? _defaultTimeout;
    try {
      final requestHeaders = await _getHeaders(withAuth: auth);
      if (headers != null) requestHeaders.addAll(headers);

      http.Response response;
      final uri = Uri.parse(url);

      switch (method) {
        case 'GET':
          response = await _httpClient
              .get(uri, headers: requestHeaders)
              .timeout(effectiveTimeout);
          break;
        case 'POST':
          response = await _httpClient
              .post(
                uri,
                headers: requestHeaders,
                body: body != null ? jsonEncode(body) : null,
              )
              .timeout(effectiveTimeout);
          break;
        case 'PUT':
          response = await _httpClient
              .put(
                uri,
                headers: requestHeaders,
                body: body != null ? jsonEncode(body) : null,
              )
              .timeout(effectiveTimeout);
          break;
        case 'DELETE':
          response = await _httpClient
              .delete(uri, headers: requestHeaders)
              .timeout(effectiveTimeout);
          break;
        default:
          throw ArgumentError('Unsupported HTTP method: $method');
      }

      // Handle 401 with token refresh retry
      if (response.statusCode == 401 && retry) {
        final refreshed = await refreshAccessToken();
        if (refreshed) {
          return _executeRequest(
            method: method,
            url: url,
            headers: headers,
            body: body,
            auth: auth,
            retry: false,
            timeout: effectiveTimeout,
          );
        }
      }

      final decoded = _safeDecode(response);
      if (_ok(response.statusCode)) {
        return {'success': true, 'data': decoded};
      }
      debugPrint(
        'API $method ERROR $url ${response.statusCode} ${response.body}',
      );
      return {
        'success': false,
        'error': decoded,
        'status_code': response.statusCode,
      };
    } catch (e) {
      final apiError = _classifyError(e, url);
      debugPrint(
        'API $method EXCEPTION $url: ${apiError.type} - ${apiError.message}',
      );
      return {
        'success': false,
        'error': apiError.message,
        'error_type': apiError.type.name,
        'status_code': apiError.type == _ApiErrorType.timeout ? 408 : null,
      };
    }
  }

  // Convenience methods with appropriate timeouts
  static Future<Map<String, dynamic>> _get(
    String url, {
    bool auth = true,
    bool deduplicate = true,
  }) async {
    return _request(
      method: 'GET',
      url: url,
      auth: auth,
      deduplicate: deduplicate,
      isIdempotent: true,
    );
  }

  static Future<Map<String, dynamic>> _post(
    String url,
    Map<String, dynamic>? body, {
    bool auth = true,
    bool deduplicate = false,
    Duration? timeout,
  }) async {
    return _request(
      method: 'POST',
      url: url,
      body: body,
      auth: auth,
      deduplicate: deduplicate,
      timeout: timeout ?? _defaultTimeout,
      isIdempotent: false,
    );
  }

  static Future<Map<String, dynamic>> _put(
    String url,
    Map<String, dynamic>? body, {
    bool auth = true,
    Duration? timeout,
  }) async {
    return _request(
      method: 'PUT',
      url: url,
      body: body,
      auth: auth,
      deduplicate: false,
      timeout: timeout ?? _defaultTimeout,
      isIdempotent: true,
    );
  }

  static Future<Map<String, dynamic>> _delete(
    String url, {
    bool auth = true,
    Duration? timeout,
  }) async {
    return _request(
      method: 'DELETE',
      url: url,
      auth: auth,
      deduplicate: false,
      timeout: timeout ?? _defaultTimeout,
      isIdempotent: true,
    );
  }

  // --- All existing API methods below, using the new _get/_post/_put/_delete ---

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      final prefs = await _prefs;
      String deviceId = prefs.getString('device_id') ?? '';
      if (deviceId.isEmpty) {
        deviceId = 'flutter_${DateTime.now().millisecondsSinceEpoch}';
        await prefs.setString('device_id', deviceId);
      }

      // Register device with device management service (Flutter-side 2-device limit)
      final deviceResult = await DeviceManagementService.registerCurrentDevice(
        deviceId: deviceId,
        deviceName: 'Flutter App',
        deviceType: 'mobile',
      );

      if (!deviceResult.success) {
        // Device limit reached
        return {
          'success': false,
          'error': deviceResult.message,
          'error_type': 'device_limit_exceeded',
          'status_code': 403,
          'registered_devices': deviceResult.registeredDevices
              ?.map((d) => d.toJson())
              .toList(),
        };
      }

      final response = await _httpClient
          .post(
            Uri.parse('$apiBase/login/'),
            headers: await _getHeaders(withAuth: false),
            body: jsonEncode({
              'email': email,
              'password': password,
              'device_id': deviceId,
              'device_name': 'Flutter App',
              'device_type': 'mobile',
            }),
          )
          .timeout(_authTimeout);

      final data = _safeDecode(response);
      if (response.statusCode == 200 && data is Map) {
        if (data['access'] != null) {
          await prefs.setString('auth_token', data['access'].toString());
          _cachedAuthToken = data['access'].toString();
        }
        if (data['refresh'] != null) {
          await prefs.setString('refresh_token', data['refresh'].toString());
        }
        await prefs.setBool('is_logged_in', true);
        await DeviceManagementService.setCurrentDeviceId(deviceId);
        return {'success': true, 'data': data};
      }
      debugPrint('API ERROR login: ${response.statusCode} ${response.body}');
      return {
        'success': false,
        'error': data,
        'status_code': response.statusCode,
      };
    } catch (e) {
      final apiError = _classifyError(e, '$apiBase/login/');
      return {
        'success': false,
        'error': apiError.message,
        'error_type': apiError.type.name,
        'status_code': apiError.type == _ApiErrorType.timeout ? 408 : null,
      };
    }
  }

  static Future<Map<String, dynamic>> register(
    Map<String, dynamic> userData,
  ) async {
    return _post(
      '$apiBase/register/',
      userData,
      auth: false,
      timeout: _authTimeout,
    );
  }

  static Future<Map<String, dynamic>> sendRegistrationOtp({
    required String mobile,
  }) async {
    return _post(
      '$apiBase/send-registration-otp/',
      {'mobile': mobile},
      auth: false,
      timeout: _authTimeout,
    );
  }

  static Future<Map<String, dynamic>> verifyRegistrationOtp({
    required String email,
    required String otp,
  }) async {
    return _post(
      '$apiBase/verify-registration-otp/',
      {'email': email, 'otp': otp},
      auth: false,
      timeout: _authTimeout,
    );
  }

  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    return _post(
      '$apiBase/forgot-password/',
      {'email': email},
      auth: false,
      timeout: _authTimeout,
    );
  }

  static Future<Map<String, dynamic>> verifyResetOtp({
    required String email,
    required String otp,
  }) async {
    return _post(
      '$apiBase/verify-reset-otp/',
      {'email': email, 'otp': otp},
      auth: false,
      timeout: _authTimeout,
    );
  }

  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    return _post(
      '$apiBase/reset-password/',
      {'email': email, 'otp': otp, 'new_password': newPassword},
      auth: false,
      timeout: _authTimeout,
    );
  }

  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    return _post('$apiBase/change-password/', {
      'current_password': currentPassword,
      'new_password': newPassword,
      'confirm_password': confirmPassword,
    }, timeout: _authTimeout);
  }

  static Future<Map<String, dynamic>> getProfile() async {
    return _get('$apiBase/profile/');
  }

  static Future<Map<String, dynamic>> getStates() async {
    final result = await _get('$apiBase/states/', auth: false);
    if (result['success'] == true) {
      return {'success': true, 'data': _extractList(result['data'])};
    }
    return result;
  }

  static Future<Map<String, dynamic>> getUniversities({int? stateId}) async {
    final uri = Uri.parse('$apiBase/universities/').replace(
      queryParameters: {if (stateId != null) 'state_id': stateId.toString()},
    );
    final result = await _get(uri.toString(), auth: false);
    if (result['success'] == true) {
      return {'success': true, 'data': _extractList(result['data'])};
    }
    return result;
  }

  static Future<Map<String, dynamic>> getColleges({int? universityId}) async {
    final uri = Uri.parse('$apiBase/colleges/').replace(
      queryParameters: {
        if (universityId != null) 'university_id': universityId.toString(),
      },
    );
    final result = await _get(uri.toString(), auth: false);
    if (result['success'] == true) {
      return {'success': true, 'data': _extractList(result['data'])};
    }
    return result;
  }

  static Future<Map<String, dynamic>> getYears() async {
    final result = await _get('$apiBase/years/', auth: false);
    if (result['success'] == true) {
      return {'success': true, 'data': _extractList(result['data'])};
    }
    return result;
  }

  static Future<void> logout() async {
    final prefs = await _prefs;
    final deviceId = prefs.getString('device_id');
    final token = prefs.getString('auth_token');
    if (deviceId != null && token != null) {
      try {
        await _httpClient
            .post(
              Uri.parse('$apiBase/logout-device/'),
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
                'Authorization': 'Bearer $token',
              },
              body: jsonEncode({'device_id': deviceId}),
            )
            .timeout(_defaultTimeout);
      } catch (e) {
        debugPrint('Backend logout-device failed: $e');
      }
    }
    await prefs.remove('auth_token');
    await prefs.remove('refresh_token');
    await prefs.setBool('is_logged_in', false);
    await prefs.setBool('is_subscribed', false);
    _clearTokenCache();
  }

  static Future<Map<String, dynamic>> getSubjects() async {
    final result = await _get('$apiBase/tests/subjects/');
    if (result['success'] == true) {
      return {'success': true, 'data': _extractList(result['data'])};
    }
    return result;
  }

  static Future<Map<String, dynamic>> getChapters(int subjectId) async {
    final result = await _get('$apiBase/tests/subjects/$subjectId/chapters/');
    if (result['success'] == true) {
      return {'success': true, 'data': _extractList(result['data'])};
    }
    return result;
  }

  static Future<Map<String, dynamic>> getTopics(int chapterId) async {
    final result = await _get('$apiBase/tests/chapters/$chapterId/topics/');
    if (result['success'] == true) {
      return {'success': true, 'data': _extractList(result['data'])};
    }
    return result;
  }

  static Future<Map<String, dynamic>> generateTest({
    int? count,
    int? duration,
    String? examType,
    List<int>? subjectIds,
    List<int>? chapterIds,
    List<int>? topicIds,
    List<String>? examNames,
    List<int>? yearIds,
    int? subjectId,
    int? chapterId,
    int? topicId,
  }) async {
    final requestBody = {
      if (count != null) 'total_questions': count,
      if (duration != null) 'duration': duration,
      if (examType != null && examType.isNotEmpty) 'exam_type': examType,
      if (subjectIds != null && subjectIds.isNotEmpty)
        'subject_ids': subjectIds,
      if (chapterIds != null && chapterIds.isNotEmpty)
        'chapter_ids': chapterIds,
      if (topicIds != null && topicIds.isNotEmpty) 'topic_ids': topicIds,
      if (examNames != null && examNames.isNotEmpty) 'exam_names': examNames,
      if (yearIds != null && yearIds.isNotEmpty) 'year_ids': yearIds,
    };
    final result = await _post(
      '$apiBase/exams/generate-exam/',
      requestBody,
      timeout: _longTimeout,
    );
    if (result['success'] != true) return result;
    final data = result['data'];
    if (data is Map && data['success'] == false) {
      return {'success': false, 'error': data};
    }
    return {'success': true, 'data': _unwrapData(data) ?? data};
  }

  static Future<Map<String, dynamic>> startGrandTest({
    int? count,
    int? duration,
  }) async {
    final result = await _post('$apiBase/exams/start-grand-test/', {
      if (count != null) 'question_count': count,
      if (duration != null) 'duration': duration,
    }, timeout: _longTimeout);
    if (result['success'] != true) return result;
    return {
      'success': true,
      'data': _unwrapData(result['data']) ?? result['data'],
    };
  }

  static Future<Map<String, dynamic>> startMiniTest() async {
    final result = await _post(
      '$apiBase/exams/generate-mini-test/',
      {},
      timeout: _longTimeout,
    );
    if (result['success'] != true) return result;
    final data = result['data'];
    if (data is Map && data['success'] == false) {
      return {'success': false, 'error': data};
    }
    return {'success': true, 'data': _unwrapData(data) ?? data};
  }

  static Future<Map<String, dynamic>> saveAnswer(
    Map<String, dynamic> answerData,
  ) async {
    debugPrint('Ã°Å¸Å¸Â¢ ApiService.saveAnswer called');
    debugPrint('URL: $apiBase/exams/save-answer/');
    debugPrint('REQUEST BODY: $answerData');
    final result = await _post(
      '$apiBase/exams/save-answer/',
      answerData,
      timeout: _defaultTimeout,
    );
    debugPrint('Ã°Å¸Å¸Â¢ ApiService.saveAnswer response: $result');
    return result;
  }

  static Future<Map<String, dynamic>> submitTest(
    Map<String, dynamic> testData,
  ) async {
    final examId = testData['exam_id'];
    return _post(
      '$apiBase/exams/submit/$examId/',
      testData,
      timeout: _longTimeout,
    );
  }

  static Future<Map<String, dynamic>> reattemptWrongQuestions(
    int attemptId,
  ) async {
    final result = await _post(
      '$apiBase/exams/reattempt-wrong/$attemptId/',
      {},
      timeout: _longTimeout,
    );

    if (result['success'] != true) {
      return result;
    }

    final data = result['data'];
    if (data is Map && data['success'] == false) {
      return {'success': false, 'error': data};
    }

    return {'success': true, 'data': _unwrapData(data) ?? data};
  }

  static Future<Map<String, dynamic>> retestExam({
    required int originalAttemptId,
    required String mode,
    int? duration,
  }) async {
    final result = await _post('$apiBase/exams/retest-exam/', {
      'original_attempt_id': originalAttemptId,
      'mode': mode,
      'duration': duration,
    }, timeout: _longTimeout);

    if (result['success'] != true) {
      return result;
    }

    final data = result['data'];
    if (data is Map && data['success'] == false) {
      return {'success': false, 'error': data};
    }

    return {'success': true, 'data': _unwrapData(data) ?? data};
  }

  static Future<Map<String, dynamic>> retestWrongQuestions({
    required int originalAttemptId,
  }) async {
    return _post('$apiBase/exams/retest-exam/', {
      'original_attempt_id': originalAttemptId,
      'mode': 'wrong',
      'duration': null,
    }, timeout: _longTimeout);
  }

  static Future<Map<String, dynamic>> getResult(int attemptId) async {
    return _get('$apiBase/tests/result/$attemptId/');
  }

  static Future<Map<String, dynamic>> toggleBookmark({
    required int attemptId,
    required int questionId,
    required bool isBookmarked,
  }) async {
    return _post('$apiBase/exams/bookmark/', {
      'attempt_id': attemptId,
      'question_id': questionId,
      'is_bookmarked': isBookmarked,
    });
  }

  static Future<Map<String, dynamic>> guessAnswer({
    required int attemptId,
    required int questionId,
  }) async {
    return _post('$apiBase/exams/guess/', {
      'attempt_id': attemptId,
      'question_id': questionId,
    });
  }

  static Future<Map<String, dynamic>> getUserBookmarks() async {
    return _get('$apiBase/exams/student/bookmarks/');
  }

  static Future<Map<String, dynamic>> getQuestionOfTheDay() async {
    return _get('$apiBase/exams/day-speciality/', auth: false);
  }

  static Future<Map<String, dynamic>> checkTodAnswer({
    required int todId,
    required String selectedAnswer,
  }) async {
    return _post('$apiBase/exams/check-tod-answer/', {
      'tod_id': todId,
      'selected_answer': selectedAnswer,
    });
  }

  static Future<Map<String, dynamic>> submitDailyQuestionAttempt({
    required int questionId,
    required String selectedAnswer,
  }) async {
    return _post('$apiBase/exams/daily-question-answer/', {
      'question_id': questionId,
      'selected_answer': selectedAnswer,
    });
  }

  static Future<Map<String, dynamic>> toggleDailyQuestionBookmark({
    required int questionId,
  }) async {
    return _post('$apiBase/exams/daily-question-bookmark/', {
      'question_id': questionId,
    });
  }

  static Future<Map<String, dynamic>> getDailyQuestionBookmarks() async {
    return _get('$apiBase/exams/student/daily-question-bookmarks/');
  }

  static Future<Map<String, dynamic>> getSubscriptionPlans() async {
    final result = await _get('$apiBase/subscriptions/plans/');
    if (result['success'] == true) {
      return {'success': true, 'data': _extractList(result['data'])};
    }
    return result;
  }

  static Future<Map<String, dynamic>> checkSubscriptionAccess() async {
    return _get('$apiBase/subscriptions/check-access/');
  }

  static Future<Map<String, dynamic>> getMySubscription() async {
    return _get('$apiBase/subscriptions/my-subscription/');
  }

  static Future<Map<String, dynamic>> devActivateSubscription({
    int? planId,
  }) async {
    return _post('$apiBase/subscriptions/dev-activate/', {
      if (planId != null) 'plan_id': planId,
    });
  }

  static Future<Map<String, dynamic>> getTodos() async {
    final result = await _get('$apiBase/todo/');
    if (result['success'] == true) {
      return {'success': true, 'data': _extractList(result['data'])};
    }
    return result;
  }

  static Future<Map<String, dynamic>> addTodo(String title) async {
    return _post('$apiBase/todo/add/', {'title': title});
  }

  static Future<Map<String, dynamic>> updateTodo({
    required int id,
    String? title,
    bool? isCompleted,
  }) async {
    return _put('$apiBase/todo/update/$id/', {
      if (title != null) 'title': title,
      if (isCompleted != null) 'is_completed': isCompleted,
    });
  }

  static Future<Map<String, dynamic>> deleteTodo(int id) async {
    return _delete('$apiBase/todo/delete/$id/');
  }

  static Future<Map<String, dynamic>> getDailyGoalProgress() async {
    return _get('$apiBase/todo/daily-goals/progress/');
  }

  static Future<Map<String, dynamic>> registerDeviceToken({
    required String token,
  }) async {
    return _post('$apiBase/todo/daily-goals/register-device/', {
      'token': token,
    });
  }

  static Future<Map<String, dynamic>> getPerformanceOverview() async {
    return _get('$apiBase/performance/overview/');
  }

  static Future<Map<String, dynamic>> getNationalLeaderboard() async {
    return _get('$apiBase/performance/national-leaderboard/');
  }

  static Future<Map<String, dynamic>> getSubjectProficiency() async {
    return _get('$apiBase/performance/subject-proficiency/');
  }

  static Future<Map<String, dynamic>> getChapterAccuracy() async {
    return _get('$apiBase/performance/chapter-accuracy/');
  }

  static Future<Map<String, dynamic>> getTopicAccuracy() async {
    return _get('$apiBase/performance/topic-accuracy/');
  }

  static Future<Map<String, dynamic>> getPreviousHistory() async {
    return _get('$apiBase/performance/previous-history/');
  }

  static Future<Map<String, dynamic>> getStreak() async {
    return _get('$apiBase/performance/streak/');
  }

  static Future<Map<String, dynamic>> getHeatmap({int days = 140}) async {
    return _get('$apiBase/performance/heatmap/?days=$days');
  }

  static Future<Map<String, dynamic>> getPyqExams() async {
    final result = await _get('$pyqBase/api/exams/');
    if (result['success'] == true) {
      return {'success': true, 'data': _extractList(result['data'])};
    }
    return result;
  }

  static Future<Map<String, dynamic>> getPyqSubjects(int examId) async {
    final result = await _get('$pyqBase/api/exams/$examId/subjects/');
    if (result['success'] == true) {
      return {'success': true, 'data': _extractList(result['data'])};
    }
    return result;
  }

  static Future<Map<String, dynamic>> getPyqChapters(int subjectId) async {
    final result = await _get('$pyqBase/api/subjects/$subjectId/chapters/');
    if (result['success'] == true) {
      return {'success': true, 'data': _extractList(result['data'])};
    }
    return result;
  }

  static Future<Map<String, dynamic>> getPyqTopics(int chapterId) async {
    final result = await _get('$pyqBase/api/chapters/$chapterId/topics/');
    if (result['success'] == true) {
      return {'success': true, 'data': _extractList(result['data'])};
    }
    return result;
  }

  static Future<Map<String, dynamic>> startPyqTest({
    required int examId,
    required int topicId,
  }) async {
    return _post('$pyqBase/start-pyq-test/', {
      'exam_id': examId,
      'topic_id': topicId,
    }, timeout: _longTimeout);
  }

  static Future<Map<String, dynamic>> savePyqAnswer(
    Map<String, dynamic> body,
  ) async {
    return _post('$pyqBase/api/save-answer/', body);
  }

  static Future<Map<String, dynamic>> submitPyqTest(int attemptId) async {
    return _post('$pyqBase/api/submit/', {
      'attempt_id': attemptId,
    }, timeout: _longTimeout);
  }

  static Future<Map<String, dynamic>> uploadProfileImage(
    XFile imageFile,
  ) async {
    final bytes = await imageFile.readAsBytes();
    final fileName = imageFile.name.isNotEmpty
        ? imageFile.name
        : 'profile_image.jpg';
    final contentType = _getMimeTypeFromName(fileName);

    return _multipartPost(
      '$apiBase/profile/image/',
      {},
      'image',
      fileName,
      bytes,
      contentType!,
    );
  }

  static Future<Map<String, dynamic>> deleteProfileImage() async {
    return _delete('$apiBase/profile/image/');
  }

  static Future<Map<String, dynamic>> _multipartPost(
    String url,
    Map<String, String> fields,
    String fileFieldName,
    String fileName,
    Uint8List fileBytes,
    MediaType contentType,
  ) async {
    try {
      final headers = await _getHeaders();
      headers.remove('Content-Type'); // Let multipart set its own boundary

      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers.addAll(headers);
      request.fields.addAll(fields);

      request.files.add(
        http.MultipartFile.fromBytes(
          fileFieldName,
          fileBytes,
          filename: fileName,
          contentType: contentType,
        ),
      );

      final streamedResponse = await request.send().timeout(_uploadTimeout);
      final responseBody = await streamedResponse.stream.bytesToString();
      final response = http.Response(responseBody, streamedResponse.statusCode);

      final decoded = _safeDecode(response);
      if (_ok(response.statusCode)) {
        return {'success': true, 'data': decoded};
      }
      return {
        'success': false,
        'error': decoded,
        'status_code': response.statusCode,
      };
    } catch (e) {
      final apiError = _classifyError(e, url);
      return {
        'success': false,
        'error': apiError.message,
        'error_type': apiError.type.name,
        'status_code': apiError.type == _ApiErrorType.timeout ? 408 : null,
      };
    }
  }

  static MediaType? _getMimeTypeFromName(String fileName) {
    final ext = fileName.toLowerCase().split('.').last;
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'png':
        return MediaType('image', 'png');
      case 'gif':
        return MediaType('image', 'gif');
      case 'webp':
        return MediaType('image', 'webp');
      default:
        return MediaType('application', 'octet-stream');
    }
  }
}

enum _ApiErrorType {
  timeout,
  network,
  malformedResponse,
  httpError,
  authError,
  unknown,
}

class _ApiError {
  final _ApiErrorType type;
  final String message;
  final dynamic originalError;

  _ApiError({required this.type, required this.message, this.originalError});
}

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _jobIdKey = 'job_id';
  static const String _lastUploadTimeKey = 'last_upload_time';
  static const String _userDescriptionKey = 'user_description';
  static const String _isFirstTimeKey = 'is_first_time';

  static SharedPreferences? _prefs;

  // Initialize shared preferences
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Job ID management
  static Future<void> saveJobId(String jobId) async {
    await _prefs?.setString(_jobIdKey, jobId);
  }

  static String? getJobId() {
    return _prefs?.getString(_jobIdKey);
  }

  static Future<void> clearJobId() async {
    await _prefs?.remove(_jobIdKey);
  }

  // Upload time management
  static Future<void> saveLastUploadTime(DateTime time) async {
    await _prefs?.setString(_lastUploadTimeKey, time.toIso8601String());
  }

  static DateTime? getLastUploadTime() {
    String? timeString = _prefs?.getString(_lastUploadTimeKey);
    if (timeString != null) {
      return DateTime.tryParse(timeString);
    }
    return null;
  }

  // User description management
  static Future<void> saveUserDescription(String description) async {
    await _prefs?.setString(_userDescriptionKey, description);
  }

  static String? getUserDescription() {
    return _prefs?.getString(_userDescriptionKey);
  }

  static Future<void> clearUserDescription() async {
    await _prefs?.remove(_userDescriptionKey);
  }

  // First time user flag
  static Future<void> setFirstTimeUser(bool isFirstTime) async {
    await _prefs?.setBool(_isFirstTimeKey, isFirstTime);
  }

  static bool isFirstTimeUser() {
    return _prefs?.getBool(_isFirstTimeKey) ?? true;
  }

  // Clear all data
  static Future<void> clearAllData() async {
    await _prefs?.clear();
  }

  // Check if job exists
  static bool hasActiveJob() {
    return getJobId() != null;
  }

  // Get job age in minutes
  static int getJobAgeInMinutes() {
    DateTime? lastUpload = getLastUploadTime();
    if (lastUpload != null) {
      return DateTime.now().difference(lastUpload).inMinutes;
    }
    return 0;
  }
}

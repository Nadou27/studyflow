import 'package:shared_preferences/shared_preferences.dart';

abstract class StorageService {
  Future<String?> read();
  Future<void> write(String snapshot);
}

class PreferencesStorage implements StorageService {
  static const key = 'studyflow.snapshot.v1';
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  @override
  Future<String?> read() => _preferences.getString(key);
  @override
  Future<void> write(String snapshot) => _preferences.setString(key, snapshot);
}

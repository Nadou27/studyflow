import 'package:studyflow/services/storage_service.dart';

class MemoryStorage implements StorageService {
  String? snapshot;
  bool failWrites = false;
  @override
  Future<String?> read() async => snapshot;
  @override
  Future<void> write(String snapshot) async {
    if (failWrites) throw StateError('Test storage failure');
    this.snapshot = snapshot;
  }
}

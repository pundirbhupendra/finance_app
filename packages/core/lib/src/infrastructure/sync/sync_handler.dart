/// Interface for handling synchronization of specific entity types
abstract class SyncHandler {
  String get entityType;
  Future<void> syncItem({
    required String id,
    required String operation,
    required Map<String, dynamic> data,
  });
}

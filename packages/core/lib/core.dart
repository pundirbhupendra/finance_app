library core;

// Domain
export 'src/domain/entities/base_entity.dart';
export 'src/domain/failures/failure.dart';
export 'src/domain/usecases/usecase.dart';
// Infrastructure
export 'src/infrastructure/di/injection.dart';
export 'src/infrastructure/networking/api_client.dart';
export 'src/infrastructure/networking/network_info.dart';
// Export database but hide Drift-generated classes to avoid conflicts
export 'src/infrastructure/storage/database.dart' hide Expense, LendBorrow, SyncQueueData;
export 'src/infrastructure/storage/local_storage.dart';
export 'src/infrastructure/sync/sync_handler.dart';
export 'src/infrastructure/sync/sync_manager.dart';
// Utils
export 'src/utils/constants.dart';
export 'src/utils/extensions.dart';
export 'src/utils/logger.dart';

import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'package:features/src/infrastructure/di/injection.config.dart';

@InjectableInit()
void configureFeaturesDependencies(GetIt getIt, {String? environment}) {
  getIt.init(environment: environment);
}

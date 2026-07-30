import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:core/core.dart';
import 'package:features/features.dart';
import 'package:shared_ui/shared_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: Environment.supabaseUrl,
    anonKey: Environment.supabaseAnonKey,
  );

  await configureDependencies();
  configureFeaturesDependencies(getIt);

  runApp(const MultiProviderApp());
}

class MultiProviderApp extends StatelessWidget {
  const MultiProviderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<ExpenseBloc>()..add(const ExpenseEvent.loadExpenses()),
      child: MaterialApp(
        title: 'Expense Tracker',
        theme: AppTheme.light,
        home: const ExpenseListScreen(),
      ),
    );
  }
}

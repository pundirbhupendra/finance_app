import 'package:core/core.dart';
import 'package:features/features.dart';
import 'package:finance_app/config/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_ui/shared_ui.dart';

class FinanceApp extends StatelessWidget {
  const FinanceApp({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) =>
            getIt<ExpenseBloc>()..add(const ExpenseEvent.loadExpenses()),
        child: MaterialApp(
          title: AppConfig.instance.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: const ExpenseListScreen(),
        ),
      );
}

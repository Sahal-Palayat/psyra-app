import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app.dart';
import 'core/common_blocs/auth_bloc/auth_bloc.dart';
import 'core/services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  final storage = StorageService();
  final authBloc = AuthBloc(storage);

  runApp(
    BlocProvider(
      create: (_) => authBloc..add(AppStarted()),
      child: const App(),
    ),
  );
}
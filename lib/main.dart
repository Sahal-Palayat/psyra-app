import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:psyra/core/navigation/app_router.dart';
import 'core/common_blocs/auth_bloc/auth_bloc.dart';
import 'core/common_blocs/auth_bloc/auth_event.dart';  // ADD THIS IMPORT
import 'core/services/api_client_services.dart';
import 'core/services/auth_services.dart';
import 'core/services/storage_service.dart';
import 'modules/auth/pages/splash_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await ApiClient.init();
  final storage = await StorageService.getInstance();
  final authService = AuthService();
  final authBloc = AuthBloc(authService, storage);
  
  runApp(MyApp(authBloc: authBloc));
}

class MyApp extends StatelessWidget {
  final AuthBloc authBloc;
  
  const MyApp({super.key, required this.authBloc});
  
  @override
  Widget build(BuildContext context) {
    final router = createRouter(authBloc);
    return BlocProvider(
      create: (context) => authBloc..add(AppStarted()),  // ADD 'const'
      child: MaterialApp.router(
        title: 'Psyra',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.teal,
          useMaterial3: true,
        ),
        routerConfig: router,
      ),
    );
  }
}
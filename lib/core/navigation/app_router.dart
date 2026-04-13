import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:psyra/core/common_blocs/auth_bloc/auth_bloc.dart';
import 'package:psyra/core/common_blocs/auth_bloc/auth_state.dart'; 
import 'package:psyra/core/navigation/navigation_routes.dart';
import 'package:psyra/modules/assessments/assessment_selection_page.dart';
import 'package:psyra/modules/dashboard/view/pages/dashboard_page.dart';
import 'package:psyra/modules/journal/pages/journal_list_page.dart';
import 'package:psyra/modules/login/controller/login_bloc/login_bloc.dart';
import 'package:psyra/modules/login/view/pages/login_page.dart';
import 'package:psyra/modules/profile/view/pages/profile_page.dart';
import 'package:psyra/modules/signup/controller/signup_bloc/signup_bloc.dart';
import 'package:psyra/modules/signup/view/pages/signup_page.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../modules/journal/pages/create_journal_page.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListener = () => notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListener());
  }

  late final VoidCallback notifyListener;
  late final StreamSubscription _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final authState = authBloc.state;
      final isLoggedIn = authState is AuthAuthenticated;

      final location = state.matchedLocation;

      final isAuthRoute =
          location == '/login' || location == '/signup';

      if (!isLoggedIn && !isAuthRoute) {
        return '/login';
      }

      if (isLoggedIn && isAuthRoute) {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (context, state) => '/dashboard'),
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginPage(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => SignupPage(),
      ),
      GoRoute(
        path: '/journals',
        builder: (context, state) => CreateJournalPage(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) {
          final username = state.extra as String? ?? "User";
          return DashboardPage(username: username);
        },
      ),
      GoRoute(
        path:'/viewJournals',
        builder: (context, state) =>ViewJournalPage(),
      ),
      GoRoute(
        path:'/profile',
        builder: (context, state) => ProfilePage(),
      ),
      GoRoute(
        path:'/assessment',
        builder:(context,state)=> AssessmentSelectionPage(),
      )
    ],
  );
}
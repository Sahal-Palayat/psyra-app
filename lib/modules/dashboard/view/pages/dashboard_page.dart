import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:psyra/core/common_blocs/auth_bloc/auth_bloc.dart';
import 'package:psyra/core/common_blocs/auth_bloc/auth_state.dart';
import 'package:psyra/core/navigation/navigation_routes.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {

            },
          ),
        ],
      ),

      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthUnauthenticated) {
            context.go(NavigationRoutes.login);
          }
        },

        child: Center(
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {

              /// ✅ CASE 1: OTP verified (your current flow)
              if (state is AuthOtpVerified) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Hello User 👋",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        "Access Token:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        state.accessToken,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        "Refresh Token:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        state.refreshToken,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                );
              }

              /// ⏳ Loading state
              if (state is AuthLoading) {
                return const CircularProgressIndicator();
              }

              /// ❌ Error state (if you have one)
              if (state is AuthError) {
                return Text(state.message);
              }

              /// 🔄 Default fallback
              return const CircularProgressIndicator();
            },
          ),
        ),
      ),
    );
  }
}
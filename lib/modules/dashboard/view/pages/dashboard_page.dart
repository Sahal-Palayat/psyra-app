import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:psyra/core/navigation/navigation_routes.dart';
import '../../../../core/common_blocs/auth_bloc/auth_bloc.dart';
import '../../../journal/pages/create_journal_page.dart';
class DashboardPage extends StatelessWidget {
  final String username;

  const DashboardPage({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        actions: [
          IconButton(
            onPressed: () {
              context.read<AuthBloc>().add(LogoutRequested());
            },
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: Center(
        child: ElevatedButton(onPressed: (){context.push(NavigationRoutes.journals);}, child: 
                        const Text("Create",)),
      ),
    );
  }
}
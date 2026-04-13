import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:psyra/core/services/api_client_services.dart';
import 'package:psyra/modules/dashboard/view/components/activity_tile.dart';
import 'package:psyra/modules/journal/data/journal_model.dart';
import '../../../core/common_blocs/auth_bloc/auth_bloc.dart';
import '../../../core/common_blocs/auth_bloc/auth_state.dart';
import '../../../core/navigation/navigation_routes.dart';

class ViewJournalPage extends StatelessWidget {
  const ViewJournalPage({super.key});

  Future<List<JournalEntry>> fetchEntries(String token) async {
    final dio = ApiClient.dio;
    final options = Options(headers: {"Authorization": "Bearer $token"});
    try {
      final response = await dio.get("/mood-track-app", options: options);
      // Safely cast the response data to a list, defaulting to an empty list if null
      final List<dynamic> entriesData = (response.data as List?) ?? [];
      return entriesData
          .map((e) => JournalEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return Future.error("Failed to load journals: $e");
    }
  }

  String formatEntryTime(DateTime date , BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final entryDate = DateTime(date.year, date.month, date.day);
    final difference = today.difference(entryDate).inDays;

    if (difference == 0) {
      // Today - show "Today HH:mm"
      final time = TimeOfDay.fromDateTime(date);
      return "Today ${time.format(context)}";
    } else if (difference == 1) {
      // Yesterday - show "Yesterday HH:mm"
      final time = TimeOfDay.fromDateTime(date);
      return "Yesterday ${time.format(context)}";
    } else if (difference < 7) {
      return "$difference days ago";
    } else if (difference < 30) {
      final weeks = (difference / 7).floor();
      return weeks == 1 ? "1 week ago" : "$weeks weeks ago";
    } else {
      final months = (difference / 30).floor();
      return months == 1 ? "1 month ago" : "$months months ago";
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get token from AuthBloc state
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      return const Scaffold(
        body: Center(child: Text("Not logged in")),
      );
    }
    final token = authState.accessToken;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          "Journals",
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: FutureBuilder<List<JournalEntry>>(
        future: fetchEntries(token),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          final entries = snapshot.data ?? [];

          // Sort descending by updatedAt
          final sortedEntries = List<JournalEntry>.from(entries)
            ..sort((a, b) => (b.updatedAt ?? b.date)
                .compareTo(a.updatedAt ?? a.date));

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Header row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Recent Journals",
                      style: TextStyle(
                        color:Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        
                      ),
                    ),
                    
                  ],
                ),
                const SizedBox(height: 10),

                // Entry list
                if (sortedEntries.isEmpty)
                  const Center(child: Text("No journal entries found.")),
                if (sortedEntries.isNotEmpty)
                  Expanded(
                    child: ListView.builder(
                      itemCount: sortedEntries.length,
                      itemBuilder: (context, index) {
                        final entry = sortedEntries[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: ActivityTile(
                            title: "Mood: ${entry.mood}",
                            subtitle: entry.notes.isEmpty
                                ? "No notes provided"
                                : entry.notes,
                            time: formatEntryTime(
                              (entry.updatedAt ?? entry.date).toLocal(),
                              context,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
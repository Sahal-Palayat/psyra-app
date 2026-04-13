import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:psyra/core/common_blocs/auth_bloc/auth_event.dart';
import 'package:psyra/core/navigation/navigation_routes.dart';
import 'package:psyra/core/navigation/bottom_navigation_bar.dart';
import '../../../../core/common_blocs/auth_bloc/auth_bloc.dart';
import '../../../../core/common_blocs/auth_bloc/auth_state.dart';
import '../../../journal/data/journal_model.dart';
import '../components/activity_tile.dart';
import '../components/action_card.dart';
import '../components/plant_card.dart';
import '../../../../core/services/api_client_services.dart';
import 'package:intl/intl.dart';

class DashboardPage extends StatefulWidget {

  final String username;

  const DashboardPage({
    super.key,
    required this.username,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  Future<(List<JournalEntry>, String)>? _dashboardDataFuture;
  String? _lastToken;

  Future<(List<JournalEntry>, String)> _fetchDashboardData(String token) async {
    final dio = ApiClient.dio;
    final options = Options(headers: {"Authorization": "Bearer $token"});

    // Run both requests in parallel
    final responses = await Future.wait([
      dio.get("/mood-track-app", options: options),
      dio.get("/mood-track-app/getName", options: options),
    ]);

    final entriesData = responses[0].data as List;
    final entries = entriesData
        .map((e) => JournalEntry.fromJson(e as Map<String, dynamic>))
        .toList();

    final name = responses[1].data['name'] as String? ?? "User";

    return (entries, name);
  }

  double _getMoodValue(String emoji) {
    const moodValues = {
      "🤩": 5.0,
      "😄": 4.4,
      "🥰": 4.0,
      "😌": 3.4,
      "🙂": 3.0,
      "😟": 2.2,
      "😢": 1.6,
      "😣": 1.1,
    };
    return moodValues[emoji] ?? 0.0;
  }

  int _getDaysSinceLastCheckin(List<JournalEntry> entries) {
    if (entries.isEmpty) return 999;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastEntry = entries.map((e) => e.date).reduce((a, b) => a.isAfter(b) ? a : b);
    final lastDate = DateTime(lastEntry.year, lastEntry.month, lastEntry.day);
    return today.difference(lastDate).inDays.clamp(0, 999);
  }

  int _calculateConsecutiveCheckins(List<JournalEntry> entries) {
    if (entries.isEmpty) return 0;
    final entryDates = entries
        .map((e) => DateTime(e.date.year, e.date.month, e.date.day))
        .toSet();

    int streak = 0;
    final now = DateTime.now();
    DateTime checkDate = DateTime(now.year, now.month, now.day);

    while (entryDates.contains(checkDate)) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }
    return streak;
  }

  double _calculateAverageMoodScore(List<JournalEntry> entries) {
    if (entries.isEmpty) return 0;
    double total = entries.fold(0.0, (sum, e) => sum + _getMoodValue(e.mood));
    return total / entries.length;
  }

  double _calculateGrowthScore(List<JournalEntry> entries) {
    if (entries.isEmpty) return 0;

    final daysSinceLast = _getDaysSinceLastCheckin(entries);
    final consecutive = _calculateConsecutiveCheckins(entries);
    final avgMood = _calculateAverageMoodScore(entries);
    final totalEntries = entries.length;

    // Ported from TS: Recent check-in bonus (up to 20 points)
    final recentBonus = daysSinceLast <= 1 ? 20.0 : (20.0 - (daysSinceLast * 5.0)).clamp(0.0, 20.0);
    
    // Consecutive check-in bonus (up to 30 points)
    final consecutiveBonus = (consecutive * 3.0).clamp(0.0, 30.0);
    
    // Mood score contribution (up to 30 points)
    final moodScore = (avgMood / 5.0) * 30.0;
    
    // Total entries contribution (up to 20 points)
    final entriesScore = (totalEntries / 30.0 * 20.0).clamp(0.0, 20.0);

    return (recentBonus + consecutiveBonus + moodScore + entriesScore).clamp(0.0, 100.0);
  }

  String _getPlantHealth(List<JournalEntry> entries) {
    if (entries.isEmpty) return "wilted";
    final daysSinceLast = _getDaysSinceLastCheckin(entries);
    final consecutive = _calculateConsecutiveCheckins(entries);
    final avgMood = _calculateAverageMoodScore(entries);

    if (daysSinceLast >= 7) return "wilted";
    if (daysSinceLast >= 3) return "tired";
    if (consecutive < 3 && avgMood < 2.5) return "tired";
    return "healthy";
  }

  String _getLastCheckInText(List<JournalEntry> entries) {
    if (entries.isEmpty) return "Never";
    final diff = _getDaysSinceLastCheckin(entries);
    if (diff == 0) return "Today";
    if (diff == 1) return "Yesterday";
    return "$diff days ago";
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        // 🔒 Not logged in
        if (state is! AuthAuthenticated) {
          return const Scaffold(
            body: Center(child: Text("Not logged in")),
          );
        }

        final token = state.accessToken;
        // Only refresh the future if the token has changed
        if (_lastToken != token) {
          _lastToken = token;
          _dashboardDataFuture = _fetchDashboardData(token);
        }
        DateTime now = DateTime.now();
        String formattedDate = DateFormat('EEEE, MMMM d, yyyy').format(now);

        return Scaffold(
          backgroundColor: Colors.grey.shade100,
          appBar: AppBar(
            backgroundColor: Colors.white,
            title: Image.asset(
              "assets/images/logo.png",
              width: 70,
              height: 70,
            ),
            centerTitle: true,
            elevation: 0,
            actions: [
              IconButton(
                onPressed: () => context.read<AuthBloc>().add(LogoutRequested()),
                icon: const Icon(Icons.logout),
                color:Colors.black,
              )
            ],
          ),
          body: FutureBuilder<(List<JournalEntry>, String)>(
            future: _dashboardDataFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              }

              final entries = snapshot.data?.$1 ?? <JournalEntry>[];
              final username = snapshot.data?.$2 ?? "User";
              
              // Sort entries by date descending for the activity list
              final sortedEntries = List<JournalEntry>.from(entries)
                ..sort((a, b) => b.date.compareTo(a.date));

              final growth = _calculateGrowthScore(entries);
              final streak = _calculateConsecutiveCheckins(entries);
              final lastCheckIn = _getLastCheckInText(entries);
              final health = _getPlantHealth(entries);
              final daysSinceLast = _getDaysSinceLastCheckin(entries);

              return RefreshIndicator(
                onRefresh: () async {
                  setState(() {
                    _dashboardDataFuture = _fetchDashboardData(token);
                  });
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding:const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: LinearGradient(
                            colors:[
                              Colors.teal.shade200.withOpacity(0.5),
                              Colors.teal.shade200.withOpacity(0.4),
                              Colors.teal.shade200.withOpacity(0.3),
                            ],
                            begin:Alignment.centerLeft,
                            end:Alignment.centerRight,),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children:[
                            Row(
                              children: [
                                Text("Welcome, ",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold, // Already black
                                  color:Colors.black),
                                ),
                                const SizedBox(width:10),
                                Expanded(
                                  child: Text(username,
                                  overflow: TextOverflow.ellipsis,
                                  style:TextStyle(
                                    color: Colors.teal.shade700,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold
                                  )),
                                )
                              ],
                            )
                            ,
                            const SizedBox(height:10),
                            Text('"Small steps daily lead to big changes over time."',
                            style:TextStyle(
                              color:Colors.grey,
                              fontSize:16,
                              fontStyle: FontStyle.italic,
                            )),
                            const SizedBox(height:10),
                            Text(formattedDate,
                            style:TextStyle(
                              fontSize:14,
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                            ))
                          ],
                        )
                      ),
                      
                      const SizedBox(height: 20),
                      PlantCard(
                        growth: growth,
                        streak: streak,
                        lastCheckIn: lastCheckIn,
                        health: health,
                        daysSinceLast: daysSinceLast,
                      ),
                      const SizedBox(height: 20),
                      Text("QUICK ACTIONS",
                          style: TextStyle(fontWeight: FontWeight.bold,color:Colors.black.withOpacity(0.5),
                      )),
                      const SizedBox(height: 10),
                      GridView.count(
                        crossAxisCount: 2,
                        childAspectRatio: 0.75,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        children: [
                          ActionCard(
                            icon:Icons.local_florist,
                            color:Colors.green,
                            title: "Daily Check-in",
                            subtitle:"Treat your mind like a plant, and watch it grow",
                            onTap: () => context.push(NavigationRoutes.journals),
                          ),
                          ActionCard(
                            icon:Icons.calendar_today,
                            color:Colors.tealAccent,
                            title: "Package Details",
                            subtitle:"View your package information and progress",
                            // onTap: () => context.push(NavigationRoutes.journals),
                          ),
                          ActionCard(
                            icon:Icons.psychology,
                            color:Colors.purple,
                            title: "Quick Assessment",
                            subtitle:"Take a quick mental health assessment",
                            // onTap: () => context.push(NavigationRoutes.journals),
                          ),
                          ActionCard(
                            icon:Icons.contact_support,
                            color:Colors.blue,
                            title: "Need any help?",
                            subtitle:"We are here to support your wellness journey",
                            // onTap: () => context.push(NavigationRoutes.journals),
                          ),
                        ],
                      ),
                      // const SizedBox(height: 20),
                      // const Row(
                      //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //   children: [
                      //     Text("RECENT ACTIVITY",
                      //         style: TextStyle(fontWeight: FontWeight.bold)),
                      //     Text("View All", style: TextStyle(color: Colors.blue)),
                      //   ],
                      // ),
                      // const SizedBox(height: 10),
                      // ...sortedEntries.map((e) => Padding(
                      //       padding: const EdgeInsets.only(bottom: 8.0),
                      //       child: ActivityTile(
                      //         title: "Mood: ${e.mood}",
                      //         subtitle: e.notes.isEmpty ? "No notes provided" : e.notes,
                      //         time: "${e.date.hour}:${e.date.minute.toString().padLeft(2, '0')}",
                      //       ),
                      //     )),
                    ],
                  ),
                ),
              );
            },
          ),
          bottomNavigationBar: const AppBottomNavigationBar(currentIndex: 0),
        );
      },
    );
  }
}
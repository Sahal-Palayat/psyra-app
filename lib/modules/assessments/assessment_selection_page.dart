import 'package:flutter/material.dart';
import 'package:psyra/core/navigation/bottom_navigation_bar.dart';
import '../assessments/questionnaire_page.dart';

class AssessmentSelectionPage extends StatelessWidget {
  const AssessmentSelectionPage({super.key});

  final List<Map<String, dynamic>> concerns = const [
    {'id': 'depression', 'name': 'Depression', 'icon': Icons.mood_bad},
    {'id': 'ocd', 'name': 'Obsessive Compulsive Disorder', 'icon': Icons.repeat},
    {'id': 'panic', 'name': 'Panic Attacks', 'icon': Icons.bolt},
    {'id': 'personality', 'name': 'Personality Disorders', 'icon': Icons.face},
    {'id': 'anxiety', 'name': 'Anxiety Disorders', 'icon': Icons.psychology_alt},
    {'id': 'stress', 'name': 'Stress', 'icon': Icons.spa},
    {'id': 'sexual', 'name': 'Sexual Issues', 'icon': Icons.favorite_border},
    {'id': 'relationship', 'name': 'Relationship Issues', 'icon': Icons.people_outline},
    {'id': 'work', 'name': 'Work Related Challenges', 'icon': Icons.work_outline},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("How is my mind?", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      bottomNavigationBar: const AppBottomNavigationBar(currentIndex: 1),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "General Assessment",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const QuestionnairePage(title: "General Assessment"),
                ),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Colors.teal, Colors.tealAccent]),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.teal.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("General Assessment", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text("Complete mental health overview", style: TextStyle(color: Colors.white70, fontSize: 14)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              "Specific Concerns",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: concerns.length,
              itemBuilder: (context, index) {
                final item = concerns[index];
                return InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuestionnairePage(
                        title: item['name'],
                        concern: item['id'],
                      ),
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(item['icon'], color: Colors.teal, size: 30),
                        const SizedBox(height: 8),
                        Text(
                          item['name'],
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
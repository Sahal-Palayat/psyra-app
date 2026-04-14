import 'package:flutter/material.dart';
import '../assessments/assessment_model.dart';

class AssessmentResultPage extends StatelessWidget {
  final AssessmentResult result;
  const AssessmentResultPage({super.key, required this.result});

  String _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'minimal':
        return 'green';
      case 'mild':
        return 'blue';
      case 'moderate':
        return 'orange';
      case 'moderately severe':
        return 'deep orange';
      case 'severe':
        return 'red';
      default:
        return 'teal';
    }
  }

  String _getSeverityIcon(String severity) {
    switch (severity.toLowerCase()) {
      case 'minimal':
        return '😊';
      case 'mild':
        return '🙂';
      case 'moderate':
        return '😐';
      case 'moderately severe':
        return '😟';
      case 'severe':
        return '😔';
      default:
        return '📊';
    }
  }

  @override
  Widget build(BuildContext context) {
    final severityColor = _getSeverityColor(result.severity);
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(30.0),
            child: Column(
              children: [
              const Icon(Icons.analytics_outlined, size: 80, color: Colors.teal),
              const SizedBox(height: 24),
              const Text(
                "Your Results are Ready",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                result.title,
                style: const TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  shape: BoxShape.circle,
                ),
                child: Column(
                  children: [
                    Text(
                      "${result.totalScore}",
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                    const Text(
                      "Score",
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _getSeverityIcon(result.severity),
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    result.severity.toUpperCase(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.teal,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  result.advice,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade700,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Show summary of answers
              ExpansionTile(
                title: const Text(
                  "View Your Answers",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                children: result.answers.map((answer) {
                  return ListTile(
                    title: Text(
                      answer.questionText,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      "Your answer: ${answer.selectedAnswer} (Score: ${answer.selectedScore})",
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                child: const Text(
                  "BACK TO HOME",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  // Navigate to therapist booking
                  // Add your navigation logic here
                },
                child: const Text(
                  "Talk to a Specialist",
                  style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
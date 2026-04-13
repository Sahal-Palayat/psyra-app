// services/assessment_service.dart
import 'package:dio/dio.dart';
import '../core/services/api_client_services.dart';
import '../assessments/assessment_model.dart';

class AssessmentService {
  final Dio _dio = ApiClient.dio;

  Future<List<Question>> fetchQuestions(String concern) async {
    try {
      final response = await _dio.get("/assessments/$concern/questions");
      
      if (response.data['success'] == true) {
        final List<dynamic> questionsData = response.data['data']['questions'];
        return questionsData.map((q) => Question.fromJson(q)).toList();
      } else {
        throw Exception(response.data['message'] ?? 'Failed to load questions');
      }
    } catch (e) {
      throw Exception('Error fetching questions: $e');
    }
  }

  Future<AssessmentResult> submitAssessment({
    required String concern,
    required String token,
    required List<Answer> answers,
  }) async {
    try {
      final response = await _dio.post(
        "/assessments/$concern/submit",
        data: {
          'answers': answers.map((a) => a.toJson()).toList(),
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      
      if (response.data['success'] == true) {
        final data = response.data['data'];
        return AssessmentResult(
          concern: concern,
          score: data['score'],
          severity: data['severity'],
          answers: answers,
          advice: data['aiResponse'] ?? _getDefaultAdvice(data['severity'], concern),
          title: _getTitleFromConcern(concern),
        );
      } else {
        throw Exception(response.data['message'] ?? 'Failed to submit assessment');
      }
    } catch (e) {
      throw Exception('Error submitting assessment: $e');
    }
  }

  Future<AssessmentResult> submitGeneralAssessment({
    required String token,
    required int score,
    required String severity,
    required List<Map<String, String>> qaList,
  }) async {
    try {
      final response = await _dio.post(
        "/assessment-app",
        data: {
          'concern': 'general',
          'score': score,
          'severity': severity,
          'answers': qaList.map((qa) => {
            'questionText': qa['question'],
            'selectedAnswer': qa['response'],
            'selectedScore': 0,
          }).toList(),
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      
      if (response.data['success'] == true) {
        return AssessmentResult(
          concern: 'general',
          score: score,
          severity: severity,
          answers: [],
          advice: _getDefaultAdvice(severity, 'general'),
          title: 'General Assessment',
        );
      } else {
        throw Exception('Failed to save assessment');
      }
    } catch (e) {
      debugPrint('Error saving general assessment: $e');
      // Still return result even if save fails
      return AssessmentResult(
        concern: 'general',
        score: score,
        severity: severity,
        answers: [],
        advice: _getDefaultAdvice(severity, 'general'),
        title: 'General Assessment',
      );
    }
  }

  String _getDefaultAdvice(String severity, String concern) {
    final adviceMap = {
      'depression': {
        'mild': "Consider lifestyle changes, regular exercise, and speaking with a counselor.",
        'moderate': "We recommend speaking with a mental health professional. Consider therapy.",
        'severe': "Please seek immediate professional help. Contact a psychiatrist.",
      },
      'anxiety': {
        'mild': "Practice relaxation techniques, mindfulness, and stress management.",
        'moderate': "Therapy (CBT) is recommended. Speak with a mental health professional.",
        'severe': "Immediate professional help is recommended. See a psychiatrist.",
      },
      'general': {
        'Minimal symptoms': "You seem to be doing well. Keep maintaining your healthy routines!",
        'Mild symptoms': "You might be going through a rough patch. Consider talking to a friend or practicing mindfulness.",
        'Moderate symptoms': "Your scores suggest moderate distress. It might be helpful to consult with a counselor.",
        'Moderately severe symptoms': "Your symptoms are significant. We recommend reaching out to a mental health professional soon.",
        'Severe symptoms': "Please seek professional help immediately. You don't have to carry this alone.",
      },
    };
    
    return adviceMap[concern]?[severity] ?? 
           adviceMap['general']?[severity] ?? 
           "Please consult a mental health professional for personalized advice.";
  }
  
  String _getTitleFromConcern(String concern) {
    final titles = {
      'depression': 'Depression Assessment',
      'anxiety': 'Anxiety Assessment',
      'ocd': 'OCD Assessment',
      'panic': 'Panic Attacks Assessment',
      'personality': 'Personality Disorders Assessment',
      'stress': 'Stress Assessment',
      'sexual': 'Sexual Issues Assessment',
      'relationship': 'Relationship Issues Assessment',
      'work': 'Work Related Assessment',
      'general': 'General Assessment',
    };
    return titles[concern] ?? 'Assessment Result';
  }
}
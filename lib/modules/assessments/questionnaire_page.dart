// lib/modules/assessments/questionnaire_page.dart
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:psyra/core/common_blocs/auth_bloc/auth_bloc.dart';
import 'package:psyra/core/common_blocs/auth_bloc/auth_state.dart';
import 'package:psyra/core/services/api_client_services.dart';
import 'package:psyra/core/services/storage_service.dart';
import '../assessments/assessment_model.dart';
import 'assessment_result_page.dart';

class QuestionnairePage extends StatefulWidget {
  final String title;
  final String? concern;
  const QuestionnairePage({super.key, required this.title, this.concern});

  @override
  State<QuestionnairePage> createState() => _QuestionnairePageState();
}

class _QuestionnairePageState extends State<QuestionnairePage> {
  int _currentIndex = 0;
  final List<Answer> _answers = [];
  List<Question> _questions = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (widget.concern != null) {
        // Load specific concern questions from backend
        final dio = ApiClient.dio;
        final response = await dio.get("/assessments/${widget.concern}/questions");
        
        if (response.data['success'] == true) {
          final List<dynamic> questionsData = response.data['data']['questions'];
          setState(() {
            _questions = questionsData.map((q) => Question.fromJson(q)).toList();
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = "Failed to load questions";
            _isLoading = false;
          });
        }
      } else {
        // Load general assessment questions
        setState(() {
          _questions = _getGeneralAssessmentQuestions();
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Error loading questions: $e";
        _isLoading = false;
      });
    }
  }

  List<Question> _getGeneralAssessmentQuestions() {
    return [
      Question(id: "gen_q1", text: "How often do you struggle to focus?", options: _getMindOptions(["Better than usual", "Same as usual", "Less than usual", "Much less than usual"])),
      Question(id: "gen_q2", text: "Do you find it difficult to fall asleep?", options: _getMindOptions(["Not at all", "No more than usual", "Rather more than usual", "Much more than usual"])),
      Question(id: "gen_q3", text: "Do you feel productive?", options: _getMindOptions(["More so than usual", "Same as usual", "Less useful than usual", "Much less useful"])),
      Question(id: "gen_q4", text: "Are you able to make decisions easily?", options: _getMindOptions(["More so than usual", "Same as usual", "Less so than usual", "Much less capable"])),
      Question(id: "gen_q5", text: "Have you been feeling stressed most of the time?", options: _getMindOptions(["Not at all", "No more than usual", "Rather more than usual", "Much more than usual"])),
      Question(id: "gen_q6", text: "Do your problems feel too much to handle?", options: _getMindOptions(["Not at all", "No more than usual", "Rather more than usual", "Much more than usual"])),
      Question(id: "gen_q7", text: "Are you able to enjoy activities in day to day life?", options: _getMindOptions(["More so than usual", "Same as usual", "Less so than usual", "Much less than usual"])),
      Question(id: "gen_q8", text: "Do you feel able to deal with your problems?", options: _getMindOptions(["More so than usual", "Same as usual", "Less so than usual", "Much less able"])),
      Question(id: "gen_q9", text: "Have you been feeling sad or low?", options: _getMindOptions(["Not at all", "No more than usual", "Rather more than usual", "Much more than usual"])),
      Question(id: "gen_q10", text: "Have you been losing confidence?", options: _getMindOptions(["Not at all", "No more than usual", "Rather more than usual", "Much more than usual"])),
      Question(id: "gen_q11", text: "Have you been feeling worthless?", options: _getMindOptions(["Not at all", "No more than usual", "Rather more than usual", "Much more than usual"])),
      Question(id: "gen_q12", text: "Have you felt okay or somewhat happy overall?", options: _getMindOptions(["More so than usual", "About same as usual", "Less so than usual", "Much less than usual"])),
      Question(id: "gen_q13", text: "Do you feel the need for someone who can listen to you openly without judgment?", options: [
        Option(label: "Always", value: 3),
        Option(label: "Sometimes", value: 1),
        Option(label: "No need", value: 0)
      ]),
    ];
  }

  List<Option> _getMindOptions(List<String> labels) {
    return List.generate(labels.length, (i) => Option(label: labels[i], value: i));
  }

  Future<void> _handleAnswer(Option selectedOption) async {
    final currentQuestion = _questions[_currentIndex];
    
    _answers.add(Answer(
      questionId: currentQuestion.id,
      questionText: currentQuestion.text,
      selectedAnswer: selectedOption.label,
      selectedScore: selectedOption.value,
    ));

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      await _submitAssessment();
    }
  }

  Future<void> _submitAssessment() async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      final authState = context.read<AuthBloc>().state;
      if (authState is! AuthAuthenticated) {
        throw Exception('User not authenticated');
      }

      final dio = ApiClient.dio;
      final token = authState.accessToken;
      
      final storage = await StorageService.getInstance();
      final userId = await storage.getUserId();
      
      if (userId == null) {
        throw Exception('User ID not found');
      }

      final totalScore = _answers.fold(0, (sum, answer) => sum + answer.selectedScore);

      final requestBody = {
        "concern": widget.concern ?? "general",
        "answers": _answers.map((ans) => ans.toJson()).toList(),
      };

      if (widget.concern != null) {
        requestBody["score"] = totalScore;
      }

      final response = await dio.post(
        "/assessment-app/create/$userId",
        data: requestBody,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      if (response.data['success'] == true) {
        final resultData = response.data['data'];
        
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => AssessmentResultPage(
                result: AssessmentResult(
                  totalScore: resultData['score'] ?? totalScore,
                  severity: resultData['severity'] ?? _calculateSeverity(totalScore),
                  advice: resultData['advice'] ?? _getAdviceFromSeverity(resultData['severity'] ?? _calculateSeverity(totalScore)),
                  title: widget.title,
                  concern: widget.concern ?? "general",
                  answers: _answers,
                ),
              ),
            ),
          );
        }
      } else {
        throw Exception('Failed to submit assessment');
      }
    } catch (e) {
      debugPrint("Submission error: $e");
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text("Error"),
            content: Text("Failed to submit assessment: $e"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("OK"),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  String _calculateSeverity(int totalScore) {
    if (totalScore <= 20) return "minimal";
    if (totalScore <= 40) return "mild";
    if (totalScore <= 60) return "moderate";
    if (totalScore <= 80) return "moderately severe";
    return "severe";
  }

  String _getAdviceFromSeverity(String severity) {
    switch (severity) {
      case "minimal":
        return "You seem to be doing well. Keep maintaining your healthy routines!";
      case "mild":
        return "You might be going through a rough patch. Consider talking to a friend or practicing mindfulness.";
      case "moderate":
        return "Your scores suggest moderate distress. It might be helpful to consult with a counselor.";
      case "moderately severe":
        return "Your symptoms are significant. We recommend reaching out to a mental health professional soon.";
      case "severe":
        return "Please seek professional help immediately. You don't have to carry this alone.";
      default:
        return "Consider speaking with a mental health professional for personalized advice.";
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: Colors.teal)),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                const SizedBox(height: 16),
                Text(_errorMessage!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadQuestions,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                  child: const Text("Retry", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: const CloseButton(),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: const Center(child: Text("No questions available for this assessment.")),
      );
    }

    final question = _questions[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isSubmitting
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey.shade200,
                    color: Colors.teal,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    "Question ${_currentIndex + 1} of ${_questions.length}",
                    style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    question.text,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, height: 1.3),
                  ),
                  const SizedBox(height: 40),
                  Expanded(
                    child: ListView.separated(
                      itemCount: question.options.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final opt = question.options[index];
                        return ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.black87,
                            backgroundColor: Colors.grey.shade50,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            elevation: 0,
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () => _handleAnswer(opt),
                          child: Text(
                            opt.label,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
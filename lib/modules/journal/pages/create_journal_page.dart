import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/common_blocs/auth_bloc/auth_bloc.dart';
import '../../../core/common_blocs/auth_bloc/auth_state.dart';
import '../../../core/navigation/navigation_routes.dart';
import '../../../core/services/storage_service.dart';
import '../data/journal_model.dart';
import '../data/journal_service.dart';
class CreateJournalPage extends StatefulWidget{
  const CreateJournalPage({super.key});
  @override
  State<CreateJournalPage>createState()=>_CreateJournalPageState();
}
class _CreateJournalPageState extends State<CreateJournalPage>{
  String selectedMood = "🤩";
  final TextEditingController controller = TextEditingController();
  late StorageService storage;
  final service = JournalService();
  Future<void> submit() async{
    // Get token directly from AuthBloc state for reliability
    final authState = context.read<AuthBloc>().state;
    
    if (authState is! AuthAuthenticated) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error: Session expired. Please log in again.")),
      );
      return;
    }

    final String token = authState.accessToken;
    
    final entry = JournalEntry(
      mood: selectedMood,
      notes: controller.text,
      date: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    try {
      await service.createEntry(entry, token);
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Journal Saved Successfully!")),
      );
      controller.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save: ${e.toString()}")),
      );
    }
  }
  @override
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title:const Text("New Journal",
        style:TextStyle(color:Colors.black)),
        actions: [
            TextButton(
              onPressed: () {
                context.push(NavigationRoutes.viewJournals);
              },
              child: Text("Journals",
              style:TextStyle(color:Colors.teal)),
            )
          ]
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "TODAY'S CHECK-IN",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "How are you today?",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "TAP A MOOD TO LOG TODAY",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildMoodSelector(),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          TextField(
                            controller: controller,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey.shade300),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Colors.teal),
                              ),
                              hintText: "Tell us about your day",
                              hintStyle: TextStyle(color: Colors.grey.shade400),
                            ),
                            style: const TextStyle(color: Colors.black),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: submit,
                            child: const Text("Save",style: TextStyle(color:Colors.white)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildMoodSelector() {
  final moods = [
    {"emoji": "🤩", "label": "Radiant","colors":Colors.orange},
    {"emoji": "😄", "label": "Joyful","colors":Colors.yellow},
    {"emoji": "🥰", "label": "Loved","colors":Colors.pink},
    {"emoji": "😌", "label": "Calm","colors":Colors.teal},
    {"emoji": "🙂", "label": "Okay","colors":Colors.green},
    {"emoji": "😟", "label": "Anxious","colors":Colors.purple},
    {"emoji": "😢", "label": "Sad","colors":Colors.blue},
    {"emoji": "😣", "label": "Overwhelmed","colors":Colors.red},
  ];

  return GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: moods.length,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 4, // 👈 exactly 4 per row
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 0.85, // increased height slightly to fit labels
    ),
    itemBuilder: (context, index) {
      final mood = moods[index];
      final isSelected = selectedMood == mood["emoji"];
      final Color ecolor = mood["colors"] as Color;
      final String emoji = mood["emoji"] as String;
      final String label = mood["label"] as String;

      return GestureDetector(
        onTap: () => setState(() => selectedMood = emoji),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),

          decoration: BoxDecoration(
            color: isSelected
                ? ecolor.withOpacity(0.2)
                : ecolor.withOpacity(0.1),

            borderRadius: BorderRadius.circular(14),

            border: Border.all(
              color: isSelected ? ecolor : Colors.transparent,
              width: 2,
            ),

            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 6,
                    )
                  ]
                : [],
          ),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                emoji,
                style: const TextStyle(fontSize: 26),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
}
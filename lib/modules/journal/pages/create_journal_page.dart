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
  final storage = StorageService();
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
    
    // Formats the date to YYYY-MM-DD as required by your backend
    final String formattedDate = DateTime.now().toIso8601String().split('T')[0];

    final entry = JournalEntry(mood: selectedMood, note: controller.text, date: formattedDate);
    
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
      appBar: AppBar(title:const Text("New Journal")),
      body:Padding(
        padding: const EdgeInsets.all(16),
        child:Column(
          children:[
           Container(
            padding:const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF6A11CB),
               Color(0xFF2575FC),],
               begin:Alignment.topLeft,
               end:Alignment.bottomRight,

               ),
               borderRadius: BorderRadius.circular(20),

            ),
            child:_buildMoodSelector(),
           )
            ,
            TextField(
              controller:controller,
              decoration:const InputDecoration(
                hintText:"Tell us about your day",
              ),
            ),
            ElevatedButton(onPressed: submit, child: const Text("Save"),),
            ElevatedButton(onPressed: (){
              context.push(NavigationRoutes.journals);
            }, child: const Text("View Journals"))
          ]
        )
      )
    );
  }
  Widget _buildMoodSelector() {
  final moods = [
    {"emoji": "🤩", "label": "Radiant"},
    {"emoji": "😄", "label": "Joyful"},
    {"emoji": "🥰", "label": "Loved"},
    {"emoji": "😌", "label": "Calm"},
    {"emoji": "🙂", "label": "Okay"},
    {"emoji": "😟", "label": "Anxious"},
    {"emoji": "😢", "label": "Sad"},
    {"emoji": "😣", "label": "Overwhelmed"},
  ];

  return GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: moods.length,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 4, // 👈 exactly 4 per row
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 0.9, // controls height
    ),
    itemBuilder: (context, index) {
      final mood = moods[index];
      final isSelected = selectedMood == mood["emoji"];

      return GestureDetector(
        onTap: () => setState(() => selectedMood = mood["emoji"]!),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(10),

          decoration: BoxDecoration(
            color: isSelected
                ? Colors.white
                : Colors.white.withOpacity(0.2),

            borderRadius: BorderRadius.circular(14),

            border: Border.all(
              color: isSelected ? Colors.white : Colors.transparent,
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
                mood["emoji"]!,
                style: const TextStyle(fontSize: 26),
              ),
              const SizedBox(height: 6),
              Text(
                mood["label"]!,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    },
  );
}
}
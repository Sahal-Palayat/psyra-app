  import '../model/journal_entry.dart';

  // helper function to format time
  String _formatTime(DateTime date){
    final hours = date.hour>12?date.hour-12 :date.hour;
    final minutes = date.minute.toString().padLeft(2,'0');
    final period = date.hour>=12?'PM':'AM';
    return '$hours:$minutes $period';
  }

  // helper function to get week
  String _getWeekDay(DateTime date){
    const days=['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];
    return days[date.weekday-1];
  }
  // Sort helper

  List<JournalEntry> sortEntriesByDate(List<JournalEntry>entries){
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  // Streak helper

  int calculateStreak(List<JournalEntry> entries){
    if (entries.isEmpty) {
      return 0;
    }
    final sorted = sortEntriesByDate(entries);
    int streak = 0;
    DateTime today = DateTime.now();
    for (int i=0;i<sorted.length;i++){
      final DateTime entryDate = DateTime.parse(sorted[i].date);
      if (today.difference(entryDate).inDays == streak){
        streak++;
      }else{
        break;
      }
    }
    return streak;
  }

  // Growth calculator

  double calculateGrowth(int streak){
    return (streak/30).clamp(0,1);
  }

  // Last checkin

  String getLastCheckin(List<JournalEntry> entries){
    if (entries.isEmpty){
      return "No Date";
    }
    entries.sort((a,b)=>b.timestamp.compareTo(a.timestamp));
    final last = DateTime.fromMillisecondsSinceEpoch(entries.first.timestamp);
    final now = DateTime.now();
    final difference =now.difference(last);
    if (difference.inDays==0){
      return "Today at ${_formatTime(last)}";
    }else if (difference.inDays==1){
      return "Yesterday at ${_formatTime(last)}";
    }else if (difference.inDays<=7){
      return "${_getWeekDay(last)} at ${_formatTime(last)}";
    }else if (difference.inDays<30){
      return "${difference.inDays} days ago";
    }
    else if (difference.inDays<365){
      return "${(difference.inDays/30).floor()} months ago";
    }else{
      return "${(difference.inDays/365).floor()} years ago";
    }
  }

  // Plant stage logic
  String getPlantStage(double growth){
    if (growth<0.33){
      return "assets/images/seedling.png";
    }else if (growth<0.66){
      return "assets/images/growing.png";
    }else{
      return "assets/images/mature.png";
    }
  }

  // growth text
String getGrowthText(double growth){
  if (growth<0.33){
    return "Seedling";
  }else if (growth<0.66){
    return "Growing Well";
  }else{
    return "Matured";
  }
}
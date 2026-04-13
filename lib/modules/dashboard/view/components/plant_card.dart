import 'package:flutter/material.dart';
class PlantCard extends StatelessWidget {
  final double growth;
  final int streak;
  final String lastCheckIn;
  final String health;
  final int daysSinceLast;

  const PlantCard({
    super.key,
    required this.growth,
    required this.streak,
    required this.lastCheckIn,
    required this.health,
    required this.daysSinceLast,
  });

  String getPlantImage(double growth) {
    // Mapping to the 01-05 stage logic from TS
    String stage;
    if (growth < 20) stage = "01";
    else if (growth < 40) stage = "02";
    else if (growth < 60) stage = "03";
    else if (growth < 85) stage = "04";
    else stage = "05";

    return "assets/images/Psyra Plant-$stage.png";
  }

  Color getHealthColor() => health == "healthy" ? Colors.green 
                          : health == "tired" ? Colors.orange 
                          : Colors.red;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient:LinearGradient(
          colors: [Color(0xFFEDE9F8).withOpacity(0.7), Color(0xFFEDE9F8).withOpacity(0.5),],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text("PLANT GROWTH",
                    style: TextStyle(fontWeight: FontWeight.bold,
                    color: Colors.teal)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: getHealthColor().withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(health.toUpperCase(), 
                  style: TextStyle(color: getHealthColor(), fontSize: 10, fontWeight: FontWeight.bold)),
              )
            ],
          ),
          const SizedBox(height: 10),

          const Text(
            "Treat your mind like a plant—use your daily check-in to water it.",
            style:TextStyle(
              color:Colors.grey,

            )
          ),

          const SizedBox(height: 15),

          // 🌿 Plant Image
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color:Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: Offset(2, 4),
                )
              ],
              color:Colors.teal.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child:
              Center(
            child: Image.asset(
              getPlantImage(growth),
              height: 200,
              // Visual "stuck" feedback: opacity reduces if no check-in for > 2 days
              color: daysSinceLast > 2 
                ? Colors.black.withOpacity(0.3) 
                : null,
              colorBlendMode: daysSinceLast > 2 ? BlendMode.dstIn : null,
            ),
          ),
          ),
          

          const SizedBox(height: 15),

          


          Container(
            padding:EdgeInsets.all(8),
            
            child:Column(
              children: [
                _infoRow(
                    Icons.trending_up,
                    Colors.green,
                    "Growth",
                    "${growth.toInt()}%",
                  ),
                  const SizedBox(height: 5),
                  _infoRow(
                    Icons.wb_sunny,
                    Colors.orange,
                    "Streak",
                    "$streak days",
                  ),
                  const SizedBox(height: 5),
                  _infoRow(
                    Icons.calendar_today,
                    Colors.blue,
                    "Last Check-in",
                    lastCheckIn,
                  ),
              
              
              ],
            )
          ),

          const SizedBox(height: 10),

          // 📊 Progress Bar
          LinearProgressIndicator(
            value: growth / 100,
            backgroundColor: Colors.greenAccent.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(
              growth <34
              ?Colors.deepOrange
              :growth<67
              ?Colors.amber
              :Colors.green,
            ),
          
          ),

          const SizedBox(height: 6),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text("Seedling",
                textAlign: TextAlign.left,
                style:TextStyle(
                  color:growth<34
                  ?Colors.deepOrange
                  :Colors.black
                )),
              ),
              Expanded(
                child: Text("Growing",
                textAlign: TextAlign.center,
                style:TextStyle(
                  color:growth>33 && growth<67
                  ?Colors.amber
                  :Colors.black
                )),
              ),
              Expanded(
                child: Text("Mature",
                textAlign: TextAlign.right,
                style:TextStyle(
                  color:growth>66
                  ?Colors.green
                  :Colors.black
                )),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon,Color iconColor,String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Container(
        padding:const EdgeInsets.all(8),
        decoration: BoxDecoration(
          boxShadow: [
                BoxShadow(
                  color:Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: Offset(2, 4),
                ),
          ],
          color: Colors.teal.shade100.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(
              icon,
              color:iconColor,
              size:18
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(title,
              style:TextStyle(
                color:Colors.black.withOpacity(0.8),
                fontWeight:FontWeight.bold,
                fontSize:16,
              )),
            ),
            Text(value, 
              textAlign: TextAlign.right,
              style:TextStyle(fontWeight: FontWeight.bold,
              fontSize:16,
              color:Colors.black.withOpacity(0.8),)),
          ],
        ),
      ),
    );
  }
}
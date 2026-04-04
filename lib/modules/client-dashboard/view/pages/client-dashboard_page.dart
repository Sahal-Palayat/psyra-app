import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:psyra/core/common_blocs/auth_bloc/auth_bloc.dart';
import 'package:psyra/core/navigation/navigation_routes.dart';
import 'package:psyra/modules/client-dashboard/view/pages/client-dashboard_page.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:psyra/core/services/mood_services.dart';
import 'package:psyra/modules/mood/model/journal_entry.dart';
import 'package:psyra/modules/mood/utils/mood_calculation.dart';

class ClientDashboardPage extends StatelessWidget{
  const ClientDashboardPage({super.key});
  // Helper function to format date
  String getCurrentDate(){
  return DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now());
}

  @override
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: Colors.white,
      appBar:AppBar(
        backgroundColor: Colors.white,
        elevation:0,
        titleSpacing: 0,
        title: Padding(
          padding:const EdgeInsets.symmetric(horizontal: 0),
          child :Row(
            children: [
              // Logo
              Image.asset('assets/images/psyra_logo.png'
              , height: 32,)
            ],
          )
        ),
        actions: [
          Text('Welcome,User'),
          IconButton(
            icon: const Icon(Icons.logout, color:Colors.black),
            onPressed: () {
              context.read<AuthBloc>().add(const AuthLogoutRequested());
            },
            tooltip: 'Logout',),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child:Container( 
            height:1,
            color:Colors.grey.shade300,
          )
        ),
      ),
      body:SingleChildScrollView(
        padding:const EdgeInsets.all(16),
        child : Column( 
          crossAxisAlignment: CrossAxisAlignment.start,
          children:[
            // Welcome Banner
            const Text(
              "Welcome , Sj",
              style:TextStyle(
                fontSize:22,
                fontWeight: FontWeight.bold,
                color:Colors.black,
              )
            ),
            const Text(
              '"Your mental health is a priority , not a luxury."',
              style:TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color:Colors.grey,
              )
            ),
            Text(
              getCurrentDate(),
              style:TextStyle(
                fontSize:12,
                fontWeight: FontWeight.w300,
                color:Colors.grey,
              )
            ),
            // Tree growth section
            const SizedBox(height:20),
            FutureBuilder( 
              future:MoodServices.fetchJournal(),
              builder: (context,snapshot){
                if (snapshot.connectionState==ConnectionState.waiting){
                  return const Center(child:CircularProgressIndicator());
                }
                if (snapshot.hasError){
                  return Text('Error: ${snapshot.error}');
                }
                final response = snapshot.data as Map<String,dynamic>;
                final entriesJson = response['data']['entries'] as List;
                final entries = entriesJson.map((e)=>JournalEntry.fromJson(e)).toList();

                final streak = calculateStreak(entries);
                final growth = calculateGrowth(streak);
                final lastCheckin = getLastCheckin(entries);
                final plantstage = getPlantStage(growth);

                return Container( 
                  width :double.infinity,
                  padding :const EdgeInsets.all(16),
                  decoration:BoxDecoration(
                    color:const Color(0xFFDFF5F2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child :Column( 
                    crossAxisAlignment:CrossAxisAlignment.start,
                    children:[
                      const Text("PLANT GROWTH", 
                      style :TextStyle(
                        color:Colors.teal,
                        fontSize:16,
                        fontWeight: FontWeight.bold,
                      )),
                      const Text("Treat your mind like a plant-use your daily check-in to water it.",
                      style:TextStyle(
                        color:Colors.black54,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      )),
                      const SizedBox(height:10),
                      Center(
                        child:Image.asset(plantstage,height:200),
                      ),
                      const SizedBox(height:16),
                      Row( 
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children:[
                          Icon(Icons.trending_up,size:18,color:Colors.teal),
                          const Text("Growth",
                          style:TextStyle(
                            color:Colors.black,
                            fontWeight: FontWeight.w400,
                          )),
                          Text("${(growth*100).toInt()}%",
                          style:TextStyle(
                            color:Colors.black,
                            fontWeight:FontWeight.bold,
                          )),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children:[
                          Icon(Icons.local_fire_department,size:18,color:Colors.orange),
                          const Text("Streak",
                          style:TextStyle(color:Colors.black,fontWeight: FontWeight.w400)),
                          Text("$streak days",
                          style:TextStyle(color:Colors.black,fontWeight: FontWeight.bold)),
                        
                        ]
                      ),
                      // Division
                      Padding(
                        padding :const EdgeInsets.symmetric(vertical:10),
                        child:Divider(color:Colors.grey.shade300,thickness: 1,)
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children:[
                          Icon(Icons.calendar_month,size:18,color:Colors.grey),
                          const Text("Last Check-in",style:TextStyle(color: Colors.black,fontWeight: FontWeight.w400)),
                          Text("$lastCheckin",style:TextStyle(color: Colors.black,fontWeight: FontWeight.bold)),
                        ]
                      ),
                      const SizedBox(height:12),
                      LinearProgressIndicator(
                        value:growth,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(12),
                        backgroundColor: Colors.grey.shade300,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                      ),
                      const SizedBox(height:12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children:[
                          _buildStageText("Seedling", getGrowthText(growth)=="Seedling"),
                          _buildStageText("Growing Well", getGrowthText(growth)=="Growing Well"),
                          _buildStageText("Matured", getGrowthText(growth)=="Matured"),
                        ]
                      )
                    ]
                  )
                );
               },
            ),
            Padding(
              padding:const EdgeInsets.symmetric(vertical:16),
            ),
            Text("QUICK ACTIONS",style:TextStyle(color:Colors.grey,fontSize:18,fontWeight: FontWeight.bold)),
            SizedBox(height: 10,),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:[
                IntrinsicHeight(
                  child: Row(
                    children: [
                          Expanded(
                            child: 
                              Container(
                                padding:EdgeInsets.all(10),
                                decoration:BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border:Border.all(color:Colors.grey.shade200,width:4),
                                  
                                  color:Colors.white,
                                ),
                                child:Column(
                                  children: [
                                      Icon(Icons.local_florist,color:Colors.teal),
                                      SizedBox(height: 10,),
                                      Text("Daily Check-in",style:TextStyle(color:Colors.black,fontWeight: FontWeight.bold,fontSize: 16)),
                                      SizedBox(height:10),
                                      Text("Water your plant with a quick mood check",
                                        style:TextStyle(color:Colors.grey,fontWeight: FontWeight.w300,fontSize:14)),
                                      Spacer(),
                                      TextButton(
                                        onPressed: ()=>{},
                                        child:Text("Go Now",style: TextStyle(color:Colors.blue),),
                                      )
                                  ],
                                ) 
                              ),
                            
                            ),
                            SizedBox(width:10),
                            Expanded(child: 
                              Container(
                                padding:EdgeInsets.all(10),
                                decoration:BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border:Border.all(color:Colors.grey.shade200,width:4),
                                  
                                  color:Colors.white,
                                ),
                                child:Column(
                                  children: [
                                      Icon(Icons.assessment,color:Colors.teal),
                                      SizedBox(height: 10,),
                                      Text("Quick Assessment",style:TextStyle(color:Colors.black,fontWeight: FontWeight.bold,fontSize: 16)),
                                      SizedBox(height:10),
                                      Text("Take a quick mental health assessment",
                                        style:TextStyle(color:Colors.grey,fontWeight: FontWeight.w300,fontSize:14)),
                                      Spacer(),
                                      TextButton(
                                        onPressed: ()=>{},
                                        child:Text("Go Now",style: TextStyle(color:Colors.blue),),
                                      )
                                  ],
                                ) 
                              ),
                            ),
                              
                            ],
                          ),
                ),
                        SizedBox(height:10),
                        IntrinsicHeight(
                          child: Row(
                                            children: [
                          Expanded(
                            child: 
                              Container(
                                padding:EdgeInsets.all(10),
                                decoration:BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border:Border.all(color:Colors.grey.shade200,width:4),
                                  
                                  color:Colors.white,
                                ),
                                child:Column(
                                  children: [
                                      Icon(Icons.view_in_ar,color:Colors.teal),
                                      SizedBox(height: 10,),
                                      Text("Package Details",style:TextStyle(color:Colors.black,fontWeight: FontWeight.bold,fontSize: 16)),
                                      SizedBox(height:10),
                                      Text("Manage your active therapy sessions plan",
                                        style:TextStyle(color:Colors.grey,fontWeight: FontWeight.w300,fontSize:14)),
                                      // SizedBox(height:10),
                                      Spacer(),
                                      TextButton(
                                        onPressed: ()=>{},
                                        child:Text("Go Now",style: TextStyle(color:Colors.blue),),
                                      )
                                  ],
                                ) 
                              ),
                            
                            ),
                            SizedBox(width:10),
                            Expanded(child: 
                              Container(
                                padding:EdgeInsets.all(10),
                                decoration:BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border:Border.all(color:Colors.grey.shade200,width:4),
                                  
                                  color:Colors.white,
                                ),
                                child:Column(
                                  children: [
                                      Icon(Icons.chat_bubble_outline,color:Colors.teal),
                                      SizedBox(height: 10,),
                                      Text("Need Help",style:TextStyle(color:Colors.black,fontWeight: FontWeight.bold,fontSize: 16)),
                                      SizedBox(height:10),
                                      Text("We are here to support your wellness journey.",
                                        style:TextStyle(color:Colors.grey,fontWeight: FontWeight.w300,fontSize:14)),
                                      Spacer(),
                                      TextButton(
                                        onPressed: ()=>{},
                                        child:Text("Go Now",style: TextStyle(color:Colors.blue),),
                                      )
                                  ],
                                ) 
                              ),
                            ),
                              
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
      ),
        
      
      bottomNavigationBar: BottomNavigationBar(
        type:BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        currentIndex: 0,
        onTap : (index){
          if (index==0){
            context.go(NavigationRoutes.clientDashboard);
          }else if (index==1){
            print("Pressed 2");
          }
        },
        items:[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label:'Home',
          ),
          BottomNavigationBarItem(
            icon:Icon(Icons.assessment),
            label:'Assessment'
          ),
          BottomNavigationBarItem(
            icon:Icon(Icons.people),
            label:"Therapists"
          ),
          BottomNavigationBarItem(
            icon:Icon(Icons.chat),
            label:'Chat'
          ),
          BottomNavigationBarItem(
            icon:Icon(Icons.person),
            label:'Profile',
          ),

        ],
      ),
    );
}
}
// Widget for Progression bar text and UI
Widget _buildStageText(String text,bool isActive){
  return Text(
    text,
    style:TextStyle(
      fontSize:12,
      fontWeight:isActive?FontWeight.bold:FontWeight.w400,
      color:isActive?Colors.teal:Colors.black,
    )
  );
}
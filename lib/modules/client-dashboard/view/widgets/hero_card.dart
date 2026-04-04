import 'package:flutter/material.dart';

class HeroCard extends StatelessWidget{
  final String title;
  final String subtitle;
  final String image;
  final String buttonText;

  const HeroCard({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.buttonText,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      width:double.infinity,
      padding:const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child:Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:[
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child:Image.asset(
              image,
              height:140,
              width: double.infinity,
              fit:BoxFit.cover
            ),
          ),
          const SizedBox(height:12),
          // Title
          Text(
            title,
            style:TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color:Color(0xFF0F8F83)
            )
          ),
          const SizedBox(height:6),
          // Subtitle
          Text(
            subtitle,
            style:TextStyle(color:Colors.grey.shade600),
          ),
          const SizedBox(height:12),
          // BUtton
          Text(
            buttonText,
            style:const TextStyle(
              color: Color(0xFF0F8F83),
              fontWeight: FontWeight.bold,
            )
          )
        ]
      )
    );
  }
}
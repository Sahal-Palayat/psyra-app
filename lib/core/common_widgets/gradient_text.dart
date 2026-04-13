import 'package:flutter/material.dart';
class GradientText extends StatelessWidget{
  final String text;
  const GradientText(this.text,{super.key});
  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return ShaderMask(
      shaderCallback: (bounds)=>const LinearGradient(
        begin:Alignment.centerLeft,
        end:Alignment.centerRight,
        colors:[
          Color(0xFF0D9488), // teal-600
          Color(0xFF0891B2), // cyan-600
          Color(0xFF059669), // emerald-600
        ],
        ).createShader(bounds),
        child:Text(
          text,
          style:const TextStyle(
            fontFamily: 'Caveat',
            fontSize:40,
            color:Colors.white,
          ),
        ),);
  }
}
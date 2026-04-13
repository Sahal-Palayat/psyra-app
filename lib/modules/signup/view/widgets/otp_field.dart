import 'package:flutter/material.dart';
class OtpField extends StatefulWidget{
  final TextEditingController controller;
  const OtpField({required this.controller});
  @override
  State<OtpField>createState()=>_OtpFieldState();
}
class _OtpFieldState extends State<OtpField>{
  final FocusNode _focusNode = FocusNode();
  @override
void dispose() {
  _focusNode.dispose();
  super.dispose();
}

  Widget build(BuildContext context){
    return GestureDetector(
      onTap:(){
        FocusScope.of(context).requestFocus(_focusNode);
      },
      child: Column(
        children: [
          // Hidden text field
         SizedBox(
            height: 0,
            width: 0,
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              style: const TextStyle(color: Colors.black),
              keyboardType: TextInputType.number,
              maxLength: 6,
              autofocus: true,
            ),
          ),
          // Visible OTP boxes
          ValueListenableBuilder(valueListenable: widget.controller, builder: (context,value,child){
            return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(6,(index){
              return _OtpBox(
                digit:_getDigit(index),
                isFilled:widget.controller.text.length>index,
              );
            }),
          );
          })
          
        ],
      ),
    );
  }
  String _getDigit(int index){
    if (widget.controller.text.length>index){
      return widget.controller.text[index];
    }
    return "";
  }
}
class _OtpBox extends StatelessWidget{
  final String digit;
  final bool isFilled;
  const _OtpBox({
    required this.digit,
    required this.isFilled,
  });
  @override
  Widget build(BuildContext context){
    return Container(
      width:45,
      height:55,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color:isFilled?Colors.white:const Color(0xffF5F7FA),
        border: Border.all(
          color:isFilled?Colors.teal:Colors.grey.shade300,
          width:1.5,
        ),
      ),
      child:Text(
        digit,
        style:const TextStyle(
          color: Colors.black,
          fontSize:20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:psyra/app.dart';
import 'package:psyra/core/common_blocs/auth_bloc/auth_state.dart';
import 'package:psyra/core/navigation/navigation_routes.dart';
import 'package:psyra/modules/signup/controller/signup_bloc/signup_controller.dart';
import '../../../../core/common_blocs/auth_bloc/auth_bloc.dart';
import '../../controller/signup_bloc/signup_controller.dart';
import '../../../../core/common_widgets/gradient_text.dart';
import '../widgets/otp_field.dart';

class SignupPage extends StatefulWidget{
  @override
  State<SignupPage> createState()=>_SignupPageState();

}
class _SignupPageState extends State<SignupPage>{
  late SignupController controller;
  final _formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final otpCtrl = TextEditingController();
  bool otpPhase = false;
  @override
  void initState(){
    super.initState();
      controller = SignupController(context.read<AuthBloc>());
    }
  bool isValidEmail(String email){
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
  bool isValidPhone(String phone){
    return RegExp(r'^[0-9]{10}$').hasMatch(phone);
  }
  void showError(String message) { ScaffoldMessenger.of(context).showSnackBar( SnackBar(content: Text("Failed to send OTP")), ); }
    @override
    Widget build(BuildContext context){
      return Scaffold(
        backgroundColor: const Color(0xffF5F7FA),
        // appBar: AppBar(
        //   elevation: 0,
        //   backgroundColor: Colors.transparent,
        //   centerTitle: true,
        //   title:Row(
        //     mainAxisSize: MainAxisSize.min,
        //     children: [
        //       Image.asset('assets/images/logo.png',height:70,width:70),
        //       const Icon(Icons.bolt,color: Colors.teal,),
        //       const SizedBox(width: 8,),
        //     ],
        //   )
        // ),
        body:BlocConsumer<AuthBloc,AuthState>(
          listener: (context,state){
            if (state is SignupOtpSent){
              setState(()=>otpPhase=true);
            }
            if (state is AuthAuthenticated){
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Account Created Successfully!")),
              );
              // Navigation is handled automatically by GoRouter via AuthBloc stream
            }
            if (state is AuthError){
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Invalid OTP")));
            }
          },
          builder: (context,state){
            return Center(
              child : SingleChildScrollView(
                child: Container(
                padding :const EdgeInsets.all(20),
                margin:const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color:Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 20,
                      color: Colors.black.withOpacity(0.05),
                      offset: const Offset(0, 10),
                    )
                  ]
                ),
                child:Form(
                  key:_formKey,
                  child:Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logo Center
                      Image.asset("assets/images/logo.png",width: 120,height: 40,),
                      const SizedBox(
                        width: double.infinity,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: GradientText("Create your psyra account")),
                      ),

                      const SizedBox(height:8),
                      // Subtitle
                      Text(
                        otpPhase?"Enter the OTP sent to your email":"Mental health wellness starts here.",
                        textAlign: TextAlign.center,
                        style:const TextStyle(color:Color(0xFF486A6C)),
                      ),
                      const SizedBox(height:24),
                      // Signup form
                      if (!otpPhase) ...[
                        _buildInput(
                          controller:nameCtrl,
                          label:"Full Name",
                          icon:Icons.person,
                            validator:(v)=>
                            v==null || v.isEmpty ? "Required" :null,
                        ),
                        const SizedBox(height:16),
                        _buildInput(
                          controller:emailCtrl,
                          label:"Email",
                          icon:Icons.email,
                            validator:(v){
                           if ( v==null || v.isEmpty)return "Required";
                           if (!isValidEmail(v)) return "Invalid Email";
                            }
                        ),
                        const SizedBox(height:16),
                        _buildInput(
                          controller:phoneCtrl,
                          label:"Phone number",
                          icon:Icons.phone,
                          validator:(v){
                            if (v==null || v.isEmpty) return "Required";
                            if (!isValidPhone(v)) return "Invalid Phone number";
                          }
                        ),
                        const SizedBox(height:24),
                        SizedBox(
                          width: double.infinity,
                          child:ElevatedButton(
                            style:ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape:RoundedRectangleBorder(
                                borderRadius: BorderRadiusGeometry.circular(30),
                              ),
                            ),
                            onPressed: state is AuthLoading ?null:(){
                              if (_formKey.currentState!.validate()){
                                controller.sendOtp(name: nameCtrl.text, phone: phoneCtrl.text, email: emailCtrl.text);
                              }
                            },
                            child:const Text("Create Account",
                            style:TextStyle(color:Colors.white)),
                          ),
                        ),
                        const SizedBox(height:12),
                        // Login Navigation
                        TextButton(onPressed: (){context.push(NavigationRoutes.login);}, child: 
                        const Text("Already have an account? Log in",
                        style:TextStyle(color:Colors.teal))), 
                      ],
                      // OtpPhase
                      if (otpPhase)...[
                        OtpField(controller: otpCtrl),
                        const SizedBox(height:20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: state is AuthLoading
                                ? null
                                : () {
                                    if (otpCtrl.text.length < 4) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content:
                                                Text("Invalid OTP")),
                                      );
                                      return;
                                    }

                                    controller.verifyOtp(
                                      email: emailCtrl.text,
                                      otp: otpCtrl.text,
                                    );
                                  },
                            child: const Text("Verify"),
                          ),
                        ),
                      ],

                      if (state is AuthLoading)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(),
                        ),
                      ]
                  ),
                )
                ),
              )
              );
            
          },
        )
      );
    }
  }

/// REUSABLE INPUT FIELD (clean UI)
  Widget _buildInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style:const TextStyle(color: Colors.black),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color:Colors.black),
        errorStyle: const TextStyle(color: Colors.red),
        floatingLabelStyle: const TextStyle(color:Colors.teal),
        prefixIcon: Icon(icon),
        prefixIconColor: Colors.black,
        filled: true,
        fillColor: const Color(0xffF5F7FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.teal,width:2)
        ),

      ),
    );
  }
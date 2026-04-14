import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:psyra/app.dart';
import 'package:psyra/core/common_blocs/auth_bloc/auth_state.dart';
import 'package:psyra/core/navigation/navigation_routes.dart';
import '../../../../core/common_blocs/auth_bloc/auth_bloc.dart';
import '../../controller/login_bloc/login_controller.dart';
import '../../../signup/view/widgets/otp_field.dart';
import '../../../../core/common_widgets/gradient_text.dart';

class LoginPage extends StatefulWidget{
  @override
  State<LoginPage> createState()=>_LoginPageState();

}
class _LoginPageState extends State<LoginPage>{
  late LoginController controller;
  final _formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final otpCtrl = TextEditingController();
  bool otpPhase = false;
  @override
  void initState(){
    super.initState();
      controller = LoginController(context.read<AuthBloc>());
    }
  bool isValidEmail(String email){
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
  void showError(String message) { ScaffoldMessenger.of(context).showSnackBar( SnackBar(content: Text(message)), ); }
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
            if (state is LoginOtpSent){
              setState(()=>otpPhase=true);
            }
            if (state is AuthAuthenticated){
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Login Successful!")),
              );
              // Navigation is handled automatically by GoRouter via AuthBloc stream
            }
            if (state is AuthError){
              String message = state.message;
              if (message.contains("Account not found")) {
                message = "Account not found please sign up";
              }
              showError(message);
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
                      Image.asset("assets/images/logo.png",width: 120,height: 70,),
                      const SizedBox(
                        width: double.infinity,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: GradientText("Create your psyra account")),
                      ),
                      // Text(otpPhase ? "Verify OTP" : "Login to your psyra account",
                      // style:const TextStyle(
                      //   fontSize: 20,
                      //   fontWeight: FontWeight.bold,
                      // ),
                      // textAlign: TextAlign.center,
                      // ),
                      const SizedBox(height:8),
                      // Subtitle
                      Text(
                        otpPhase ? "Enter the OTP sent to ${emailCtrl.text}" : "Mental health wellness starts here",
                        textAlign: TextAlign.center,
                        style:const TextStyle(color:Color(0xFF486A6C)),
                      ),
                      const SizedBox(height:24),
                      // Login form
                      if (!otpPhase) ...[
                        _buildInput(
                          controller:emailCtrl,
                          label:"Email",
                          icon:Icons.email,
                            validator:(v){
                           if ( v==null || v.isEmpty)return "Required" ;
                           if (!isValidEmail(v)) return "Invalid Email";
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
                                controller.sendOtp(email: emailCtrl.text.trim());
                              }
                            },
                            child:const Text("Log In",
                            style:TextStyle(color:Colors.white)),
                          ),
                        ),
                        const SizedBox(height:12),
                        // Login Navigation
                        TextButton(onPressed: (){context.push(NavigationRoutes.signup);
                        }, child: 
                        const Text("Don't have an account? Sign up",
                        style: TextStyle(color:Colors.teal),)),
                        
                      ],
                      // OtpPhase
                      if (otpPhase)...[
                        OtpField(
                          controller: otpCtrl,
                        ),
                        const SizedBox(height:20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style:ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal
                            ),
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
                                      email: emailCtrl.text.trim(),
                                      otp: otpCtrl.text.trim(),
                                    );
                                  },
                            child: const Text("Verify",
                            style:TextStyle(color:Colors.white)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              otpPhase = false;
                              otpCtrl.clear();
                            });
                          },
                          child: const Text(
                            "Change Email",
                            style: TextStyle(color: Colors.teal),
                          ),
                        ),
                      ],

                      if (state is AuthLoading)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
                          ),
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
      style: const TextStyle(color: Colors.black),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color:Colors.black),
        floatingLabelStyle:const TextStyle(color:Colors.teal),
        prefixIcon: Icon(icon),
        prefixIconColor: Colors.black,
        filled: true,
        errorStyle: const TextStyle(color: Colors.red),
        fillColor: const Color(0xffF5F7FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.teal,width:2)
        )
      ),
    );
  }
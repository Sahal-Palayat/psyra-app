import 'package:flutter/material.dart';
import '../../../../core/common_blocs/auth_bloc/auth_bloc.dart';
import '../../../../core/common_blocs/auth_bloc/auth_event.dart';

class  LoginController {
  final AuthBloc bloc;
  LoginController(this.bloc);
  void sendOtp({
    required String email,
  }){
    bloc.add(LoginSentOtpEvent(
      email:email,
    ));
  }
  void verifyOtp({
    required String email,
    required String otp,
  }){
    bloc.add(LoginVerifyOtpEvent(
      email:email,
      otp:otp,
    ));
  }
}
import 'package:flutter/material.dart';
import 'package:psyra/core/common_blocs/auth_bloc/auth_bloc.dart';
import '../../../../core/common_blocs/auth_bloc/auth_event.dart';

class  SignupController {
  final AuthBloc bloc;
  SignupController(this.bloc);
  void sendOtp({
    required String name,
    required String phone,
    required String email,
  }){
    bloc.add(SignupSendOtpEvent(
      name:name,
      email:email,
      phone:phone,
    ));
  }
  void verifyOtp({
    required String email,
    required String otp,
  }){
    bloc.add(SignupVerifyOtpEvent(
      email:email,
      otp:otp,
    ));
  }
}
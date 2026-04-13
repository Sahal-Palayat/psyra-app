import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  
  @override
  List<Object?> get props => [];
}

class AppStarted extends AuthEvent {}

class LoginSuccess extends AuthEvent {
  final String accessToken;
  final String refreshToken;
  final String? userId;
  
  const LoginSuccess({required this.accessToken, required this.refreshToken, this.userId});
  
  @override
  List<Object?> get props => [accessToken, refreshToken, userId];
}

class LogoutRequested extends AuthEvent {}

class LoginSentOtpEvent extends AuthEvent {
  final String email;
  
  const LoginSentOtpEvent({required this.email});
  
  @override
  List<Object?> get props => [email];
}

class LoginVerifyOtpEvent extends AuthEvent {
  final String email;
  final String otp;
  
  const LoginVerifyOtpEvent({required this.email, required this.otp});
  
  @override
  List<Object?> get props => [email, otp];
}

class SignupSendOtpEvent extends AuthEvent {
  final String name;
  final String email;
  final String phone;
  
  const SignupSendOtpEvent({required this.name, required this.email, required this.phone});
  
  @override
  List<Object?> get props => [name, email, phone];
}

class SignupVerifyOtpEvent extends AuthEvent {
  final String email;
  final String otp;
  
  const SignupVerifyOtpEvent({required this.email, required this.otp});
  
  @override
  List<Object?> get props => [email, otp];
}
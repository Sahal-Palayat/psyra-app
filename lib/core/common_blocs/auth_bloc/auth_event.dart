abstract class AuthEvent {
  const AuthEvent();
}

class AppStarted extends AuthEvent {}

class LoginSuccess extends AuthEvent {
  final String accessToken;
  final String refreshToken;
  final String? userId;

  const LoginSuccess({
    required this.accessToken,
    required this.refreshToken,
    this.userId,
  });
}

class LogoutRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({
    required this.email,
    required this.password,
  });
}

class AuthSignupRequested extends AuthEvent {
  final String name;
  final String email;
  final String phone;

  const AuthSignupRequested({
    required this.name,
    required this.email,
    required this.phone,
  });
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthCheckStatus extends AuthEvent {
  const AuthCheckStatus();
}

class SignupSendOtpEvent extends AuthEvent{
  final String name;
  final String email;
  final String phone;
  SignupSendOtpEvent({
    required this.name,
    required this.phone,
    required this.email,
  });

}
class SignupVerifyOtpEvent extends AuthEvent{
  final String email;
  final String otp;
  SignupVerifyOtpEvent({
    required this.email,
    required this.otp,
  });
}
class LoginSentOtpEvent extends AuthEvent{
  final String email;
  LoginSentOtpEvent({
    required this.email,
  });
}
class LoginVerifyOtpEvent extends AuthEvent{
  final String email;
  final String otp;
  LoginVerifyOtpEvent({
    required this.email,
    required this.otp,
  });
}
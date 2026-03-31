abstract class AuthState {
  const AuthState();
}
class AuthInitial extends AuthState {
  const AuthInitial();
}
// class AuthOtpVerified extends AuthState {
//   final String accessToken;
//   final String refreshToken;

//   const AuthOtpVerified({
//     required this.accessToken,
//     required this.refreshToken,
//   });
// }
class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

// class AuthAuthenticated extends AuthState {
//   final dynamic user;
//   final String token;

//   const AuthAuthenticated({
//     required this.user,
//     required this.token,
//   });
// }

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);
}
class SignupOtpSent extends AuthState{
  final String email;
  SignupOtpSent(this.email);
}
class LoginOtpSent extends AuthState{
  final String email;
  LoginOtpSent(this.email);
}
// class AuthSuccess extends AuthState{
//   final String accessToken;
//   final String refreshToken;
//   AuthSuccess(this.accessToken,this.refreshToken);
// }
class AuthAuthenticated extends AuthState{
  final String accessToken;
  final String refreshToken;
  const AuthAuthenticated({
    required this.accessToken,
    required this.refreshToken,
  });
}
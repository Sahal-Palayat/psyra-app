import 'package:psyra/core/common_blocs/auth_bloc/auth_state.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/auth_services.dart';
import '../../services/storage_service.dart';
class AppStarted extends AuthEvent{}
class LoginSuccess extends AuthEvent{
  final String token;
  LoginSuccess(this.token);
}
class LogoutRequested extends AuthEvent{}
class AuthBloc extends Bloc<AuthEvent,AuthState>{
  final authService=AuthService();
  final StorageService storage;
  AuthBloc(this.storage):super(const AuthInitial()){
    on<AppStarted>((event,emit)async{
      final token = await storage.getToken();
      final refreshToken = await storage.getRefreshToken();
      if (token!=null){
        emit(AuthAuthenticated(accessToken: token, refreshToken: refreshToken ?? ''));
      }
      else{
        emit(AuthUnauthenticated());
      }
    });
    on<LoginSuccess>((event,emit)async{
      await storage.saveTokens(accessToken: event.token, refreshToken: ''); 
      emit(AuthAuthenticated(accessToken: event.token, refreshToken: ''));
    });
    on<LogoutRequested>((event,emit)async {
      await storage .clearToken();
      emit(AuthUnauthenticated());
    });
    on<LoginSentOtpEvent>((event,emit)async{
      emit(const AuthLoading());
      try{
        await authService.sendLoginOtp(
          email:event.email,
        );
        emit(LoginOtpSent(event.email));
      }catch(e){
        emit(AuthError(e.toString()));
      }
    });
    on<LoginVerifyOtpEvent>((event,emit)async{
      emit(const AuthLoading());
      try{
        final res = await authService.verifyLoginOtp(
          email:event.email,
          otp:event.otp,
        );
        await storage.saveTokens(
          accessToken: res['accessToken'], 
          refreshToken: res['refreshToken']
        );
        emit(AuthAuthenticated(accessToken: res['accessToken'],refreshToken: res['refreshToken'],));
      }catch(e){
        emit(AuthError(e.toString()));
      }
    });
    on<SignupSendOtpEvent>((event,emit)async{
      emit(const AuthLoading());
      try{
        await authService.sendSignupOtp(
          name:event.name,
          email: event.email,
          phone:event.phone,
        );
        emit(SignupOtpSent(event.email));
      }catch(e){
        emit(AuthError(e.toString()));
      }
    });

  on<SignupVerifyOtpEvent>((event, emit) async {
      emit(const AuthLoading());

      try {
        final res = await authService.verifySignupOtp(
          email: event.email,
          otp: event.otp,
        );

        await storage.saveTokens(
          accessToken: res['accessToken'], 
          refreshToken: res['refreshToken']
        );
        emit(AuthAuthenticated(
          accessToken: res['accessToken'],
          refreshToken: res['refreshToken'],
        ));
      } catch (e) {
        emit(AuthError(e.toString()));
      }
    });
  }
}
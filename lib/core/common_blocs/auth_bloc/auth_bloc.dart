import 'package:psyra/core/common_blocs/auth_bloc/auth_state.dart';
import 'package:psyra/core/services/auth_services.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/auth_services.dart';
class AuthBloc extends Bloc<AuthEvent,AuthState>{
  final authService=AuthService();
  AuthBloc():super(const AuthInitial()){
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
        emit(AuthOtpVerified(accessToken: res['accessToken'],refreshToken: res['refreshToken'],));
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

        emit(AuthOtpVerified(
          accessToken: res['accessToken'],
          refreshToken: res['refreshToken'],
        ));
      } catch (e) {
        emit(AuthError(e.toString()));
      }
    });
  }
}
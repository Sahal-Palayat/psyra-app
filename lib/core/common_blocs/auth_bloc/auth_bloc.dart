import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import '../../services/auth_services.dart';
import '../../services/storage_service.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService authService;
  final StorageService storage;
  
  AuthBloc(this.authService, this.storage) : super(const AuthInitial()) {
    on<AppStarted>((event, emit) async {
      final token = await storage.getAccessToken();
      final refreshToken = await storage.getRefreshToken();
      if (token != null) {
        emit(AuthAuthenticated(accessToken: token, refreshToken: refreshToken ?? ''));
      } else {
        emit(AuthUnauthenticated());
      }
    });
    
    on<LoginSuccess>((event, emit) async {
      await storage.saveTokens(
        accessToken: event.accessToken, 
        refreshToken: event.refreshToken,
        userId: event.userId,
      ); 
      emit(AuthAuthenticated(accessToken: event.accessToken, refreshToken: event.refreshToken));
    });
    
    on<LogoutRequested>((event, emit) async {
      await storage.clearToken();
      emit(AuthUnauthenticated());
    });
    
    on<LoginSentOtpEvent>((event, emit) async {
      if (state is AuthLoading) return; // Prevent double-submission
      emit(const AuthLoading());
      try {
        await authService.sendLoginOtp(email: event.email);
        emit(LoginOtpSent(event.email));
      } catch (e) {
        emit(AuthError(e.toString()));
      }
    });
    
    on<LoginVerifyOtpEvent>((event, emit) async {
      if (state is AuthLoading) return;
      emit(const AuthLoading());
      try {
        final res = await authService.verifyLoginOtp(
          email: event.email,
          otp: event.otp,
        );
        await storage.saveTokens(
          accessToken: res['accessToken'], 
          refreshToken: res['refreshToken'],
          userId: res['user']?['_id'] ?? res['userId'],
        );
        emit(AuthAuthenticated(
          accessToken: res['accessToken'],
          refreshToken: res['refreshToken'],
        ));
      } catch (e) {
        emit(AuthError(e.toString()));
      }
    });
    
    on<SignupSendOtpEvent>((event, emit) async {
      if (state is AuthLoading) return;
      emit(const AuthLoading());
      try {
        await authService.sendSignupOtp(
          name: event.name,
          email: event.email,
          phone: event.phone,
        );
        emit(SignupOtpSent(event.email));
      } catch (e) {
        emit(AuthError(e.toString()));
      }
    });

    on<SignupVerifyOtpEvent>((event, emit) async {
      if (state is AuthLoading) return;
      emit(const AuthLoading());
      try {
        final res = await authService.verifySignupOtp(
          email: event.email,
          otp: event.otp,
        );
        await storage.saveTokens(
          accessToken: res['accessToken'], 
          refreshToken: res['refreshToken'],
          userId: res['user']?['_id'] ?? res['userId'],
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
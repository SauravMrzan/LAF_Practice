import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lost_n_found/features/auth/domain/usecases/login_usecase.dart';
import 'package:lost_n_found/features/auth/domain/usecases/register_usecase.dart';
import 'package:lost_n_found/features/auth/presentation/state/auth_state.dart';

// Provider
final authViewModelProvider =   NotifierProvider<AuthViewModel,AuthState>(
        () => AuthViewModel()
);

class AuthViewModel extends Notifier<AuthState>{
  late final RegisterUsecase _registerUseCase;
  late final LoginUsecase _loginUseCase;

  @override
  AuthState build() {
    _registerUseCase = ref.read(registerUsecaseProvider);
    _loginUseCase = ref.read(loginUsecaseProvider);
    return AuthState();
  }

  // Register
  Future<void> register({
    required String fullName,
    required String email,
    String? phoneNumber,
    String? batchId,
    required String username,
    required String password,
    // required String confirmPassword,
  }) async {
    state = state.copyWith(status: AuthStatus.loading);
    // wait for 2 seconds
    await Future.delayed(const Duration(seconds: 2));
    final params = RegisterUsecaseParams(
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
        batchId: batchId,
        username: username,
        password: password,
        // confirmPassword: confirmPassword
    );

    final result = await _registerUseCase(params);
    result.fold(
        (failure){
          state = state.copyWith(
              status: AuthStatus.error,
              errorMessage: failure.message
          );
        }, (isRegistered){
          if(isRegistered) {
            state = state.copyWith(status: AuthStatus.registered);
          }else{
            state = state.copyWith(
              status: AuthStatus.error,
              errorMessage: 'Registration failed'
            );
          }
        }
    );
  }

  // Login
  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading);
    final params = LoginUsecaseParams(
      email: email,
      password: password,
    );
    final result = await _loginUseCase(params);
    result.fold(
          (failure) {
        state = state.copyWith(
            status: AuthStatus.error,
            errorMessage: failure.message
        );
      }, (authEntity) {
      state = state.copyWith(
          status: AuthStatus.authenticated,
          authEntity: authEntity
      );
    },
    );
  }
}
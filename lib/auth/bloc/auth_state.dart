part of 'auth_cubit.dart';

@immutable
abstract class AuthState {}

class AuthInitial extends AuthState {}
class LoginSuccessState extends AuthState {}

class LoginErrorState extends AuthState {}

class LoginLoadingState extends AuthState {}
class RegisterSuccessState extends AuthState {
  final String token;
  RegisterSuccessState(this.token);
}

class RegisterErrorState extends AuthState {
  final String error;
  RegisterErrorState(this.error);
}

class RegisterLoadingState extends AuthState {}
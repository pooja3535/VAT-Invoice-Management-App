import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object> get props => [];
}
class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthFailed extends AuthState {
  final String message;

  AuthFailed({required this.message});

  @override
  List<Object> get props => [message];
}
  
class AuthAuthenticated extends AuthState {
  final String userId;

  AuthAuthenticated({required this.userId});

  @override
  List<Object> get props => [userId];
}
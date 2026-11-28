import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
  import 'auth_event.dart';
  import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  AuthBloc() : super(AuthInitial()) {
    on<LoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final result = await _auth.signInWithEmailAndPassword(
          email: event.email.trim(),
          password: event.password.trim(),
        );
        if (result.user != null) {
        emit(AuthAuthenticated(userId: result.user!.uid));
      } else {
        emit(AuthFailed(message: 'Invalid email or password'));
      }
      } on FirebaseAuthException catch (e) {
        emit(AuthFailed(message: e.message ?? 'An error occurred'));
      }
      catch (e) {
        emit(AuthFailed(message: e.toString()));
      }
    });
    on<LogoutRequested>((event, emit) async {
      emit(AuthUnauthenticated());
      try {
        await _auth.signOut();
        emit(AuthInitial());
      } catch (e) {
        emit(AuthFailed(message: e.toString()));
      }
    });
    on<CheckAuthStatus>((event, emit) async {
      final user = _auth.currentUser;
      if (user != null) {
        emit(AuthAuthenticated(userId: user.uid));
      } else {
        emit(AuthUnauthenticated());
      }
    });
  }
}
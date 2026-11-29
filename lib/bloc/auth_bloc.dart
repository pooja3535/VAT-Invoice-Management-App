import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  StreamSubscription<User?>? _sub;

  AuthBloc() : super(AuthLoading()) {
    _sub = _auth.authStateChanges().listen((user) {
      if (user != null) {
        add(FirebaseUserChanged(user.uid));
      } else {
        add(FirebaseUserLoggedOut());
      }
    });

    on<FirebaseUserChanged>((event, emit) {
      emit(AuthAuthenticated(userId: event.uid));
    });

    on<FirebaseUserLoggedOut>((event, emit) {
      emit(AuthUnauthenticated());
    });

    on<LoginRequested>((event, emit) async {
  emit(AuthLoading());
  try {
    await _auth.signInWithEmailAndPassword(
      email: event.email.trim(),
      password: event.password.trim(),
    );
  } on FirebaseAuthException catch (e) {
    String msg = 'Login failed';
    if (e.code == 'user-not-found' || 
        e.code == 'wrong-password' || 
        e.code == 'invalid-credential' ||
        e.code == 'invalid-email') {
      msg = 'You entered wrong credentials. Please check your email & password.';
    } else if (e.code == 'user-disabled') {
      msg = 'Your account is disabled. Contact admin.';
    } else if (e.code == 'too-many-requests') {
      msg = 'Too many attempts. Try again later.';
    } else if (e.code == 'network-request-failed') {
      msg = 'No internet connection.';
    } else {
      msg = e.message ?? 'Login failed';
    }
    emit(AuthFailed(message: msg));
    emit(AuthUnauthenticated());
  } catch (e) {
    emit(AuthFailed(message: 'You entered wrong credentials.'));
    //emit(AuthUnauthenticated());
  }
});

    on<LogoutRequested>((event, emit) async {
      await _auth.signOut();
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

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}